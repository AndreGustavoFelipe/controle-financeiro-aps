import 'dart:async';

import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;
  late Categoria alimentacao;
  late Categoria transporte;

  setUpAll(() => initializeDateFormatting('pt_BR'));

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    transporte = await categoria(db, ana, 'Transporte', TipoLancamento.despesa);
    final servico = criarLancamentos(db, conta.sessao);
    for (final (categoriaId, data) in [
      (alimentacao.id, DateTime(2026, 10, 31)),
      (alimentacao.id, DateTime(2026, 11, 10)),
      (transporte.id, DateTime(2026, 11, 20)),
    ]) {
      await servico.registrar(
        tipo: TipoLancamento.despesa,
        categoriaId: categoriaId,
        valor: Decimal.one,
        data: data,
      );
    }
  });
  tearDown(() => db.close());

  Future<LancamentosViewModel> criarVm() async {
    final vm = LancamentosViewModel(
      servico: criarLancamentos(db, conta.sessao),
      agora: () => agoraFixo,
    );
    addTearDown(vm.dispose);
    await vm.ler();
    return vm;
  }

  Future<Duration> esperarItensNovos(final LancamentosViewModel vm) {
    final relogio = Stopwatch()..start();
    final antes = vm.itens;
    final aplicado = Completer<Duration>();
    void ouvir() {
      if (identical(vm.itens, antes) || aplicado.isCompleted) return;
      vm.removeListener(ouvir);
      aplicado.complete(relogio.elapsed);
    }

    vm.addListener(ouvir);
    return aplicado.future.timeout(const Duration(seconds: 5));
  }

  test('abre sem filtro, com todas as categorias', () async {
    final vm = await criarVm();

    expect(vm.itens, hasLength(3));
    expect(vm.filtrando, isFalse);
    expect(vm.categorias.map((final c) => c.id), contains(transporte.id));
  });

  test('os filtros se juntam e aplicam só depois da espera', () async {
    final vm = await criarVm();
    final aplicado = esperarItensNovos(vm);

    vm
      ..alterarCategoria(alimentacao.id)
      ..alterarPeriodo(DateTime(2026, 11), DateTime(2026, 11, 30));

    expect(vm.filtrando, isTrue);
    expect(vm.itens, hasLength(3));
    expect(
      await aplicado,
      greaterThanOrEqualTo(const Duration(milliseconds: 250)),
    );
    expect(vm.itens.single.lancamento.dataLancamento, DateTime(2026, 11, 10));
  });

  test(
    'limpar o período volta a mostrar todo o histórico da categoria',
    () async {
      final vm = await criarVm();
      var aplicado = esperarItensNovos(vm);
      vm
        ..alterarPeriodo(DateTime(2026, 11), DateTime(2026, 11, 30))
        ..alterarCategoria(alimentacao.id);
      await aplicado;
      expect(vm.itens, hasLength(1));

      aplicado = esperarItensNovos(vm);
      vm.limparPeriodo();
      await aplicado;

      expect(vm.de, isNull);
      expect(vm.itens, hasLength(2));
    },
  );

  test('nada no filtro deixa a lista vazia, ainda filtrando', () async {
    final vm = await criarVm();
    final aplicado = esperarItensNovos(vm);

    vm.alterarPeriodo(DateTime(2026, 12), DateTime(2026, 12, 31));
    await aplicado;

    expect(vm.itens, isEmpty);
    expect(vm.filtrando, isTrue);
  });

  test(
    'agrupa por dia, do mais novo ao mais velho, com o rótulo do dia',
    () async {
      final servico = criarLancamentos(db, conta.sessao);
      for (final data in [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 1),
        DateTime(2026, 11, 30),
        DateTime(2025, 12, 2),
      ]) {
        await servico.registrar(
          tipo: TipoLancamento.despesa,
          categoriaId: alimentacao.id,
          valor: Decimal.one,
          data: data,
        );
      }
      final vm = await criarVm();

      expect(vm.grupos.map((final g) => g.rotulo), [
        'Hoje',
        'Ontem',
        'Sexta-feira, 20 de novembro',
        'Terça-feira, 10 de novembro',
        'Sábado, 31 de outubro',
        '2 de dezembro de 2025',
      ]);
      expect(vm.grupos.first.itens, hasLength(2));
      expect(vm.grupos.expand((final g) => g.itens), hasLength(7));
    },
  );

  test('a categoria escolhida acompanha o filtro', () async {
    final vm = await criarVm();
    expect(vm.categoriaEscolhida, isNull);

    vm.alterarCategoria(transporte.id);

    expect(vm.categoriaEscolhida?.nome, 'Transporte');
  });

  test('limpar os filtros tira período e categoria numa leitura só', () async {
    final vm = await criarVm();
    var aplicado = esperarItensNovos(vm);
    vm
      ..alterarPeriodo(DateTime(2026, 11), DateTime(2026, 11, 30))
      ..alterarCategoria(transporte.id);
    await aplicado;
    expect(vm.itens, hasLength(1));

    var leituras = 0;
    void contar() => leituras++;
    aplicado = esperarItensNovos(vm);
    vm.limparFiltros();
    vm.addListener(contar);
    await aplicado;
    vm.removeListener(contar);

    expect(vm.filtrando, isFalse);
    expect(vm.de, isNull);
    expect(vm.ate, isNull);
    expect(vm.categoriaEscolhida, isNull);
    expect(vm.itens, hasLength(3));
    expect(leituras, 1);
  });
}
