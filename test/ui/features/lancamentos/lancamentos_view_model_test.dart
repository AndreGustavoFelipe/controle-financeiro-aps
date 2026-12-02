import 'dart:async';

import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;
  late Categoria alimentacao;
  late Categoria transporte;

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
}
