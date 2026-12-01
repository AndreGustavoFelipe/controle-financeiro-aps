import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view_model.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  late AppDatabase db;
  late Conta conta;
  late OrcamentoService servico;
  late int ana;
  late Categoria alimentacao;
  late Categoria transporte;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = criarOrcamento(db, conta.sessao);
    ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    transporte = await categoria(db, ana, 'Transporte', TipoLancamento.despesa);
  });
  tearDown(() => db.close());

  Future<LimitesViewModel> criarVm({final DateTime? competencia}) async {
    final vm = LimitesViewModel(
      servico: servico,
      competencia: competencia,
      agora: () => agoraFixo,
    );
    await vm.ler();
    return vm;
  }

  Future<Map<int, Decimal>> gravados() async => {
    for (final l in await db.limiteDao.doMes(ana, DateTime(2026, 12)))
      l.categoriaId: l.limite,
  };

  test('abre com as categorias de despesa e o limite atual somado', () async {
    await servico.definirLimites(DateTime(2026, 12), {
      alimentacao.id: _d('400'),
    });

    final vm = await criarVm(competencia: DateTime(2026, 12, 20));

    expect(vm.competencia, DateTime(2026, 12));
    expect(
      vm.categorias.every(
        (final c) => c.categoria.tipo == TipoLancamento.despesa,
      ),
      isTrue,
    );
    expect(
      vm.categorias
          .firstWhere((final c) => c.categoria.id == alimentacao.id)
          .limite,
      _d('400'),
    );
    expect(vm.total, _d('400'));
  });

  test('sem competência, abre no mês de hoje', () async {
    final vm = await criarVm();
    expect(vm.competencia, DateTime(2026, 12));
  });

  test('os limites gravam e somam', () async {
    final vm = await criarVm()
      ..alterarLimite(alimentacao.id, _d('500'), vazio: false)
      ..alterarLimite(transporte.id, _d('250.5'), vazio: false);
    expect(vm.total, _d('750.5'));

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    expect(vm.mensagemDeSucesso, 'Limites salvos.');
    expect(await gravados(), {
      alimentacao.id: _d('500'),
      transporte.id: _d('250.5'),
    });
  });

  test('o campo apagado remove o limite', () async {
    await servico.definirLimites(DateTime(2026, 12), {
      alimentacao.id: _d('400'),
    });
    final vm = await criarVm()
      ..alterarLimite(alimentacao.id, null, vazio: true);
    expect(vm.total, Decimal.zero);

    await vm.salvar.execute();

    expect(await gravados(), isEmpty);
  });

  test(
    'zero e texto inválido bloqueiam na hora, no campo da categoria',
    () async {
      final vm = await criarVm()
        ..alterarLimite(alimentacao.id, Decimal.zero, vazio: false);
      final pendencia = vm.pendenciaDe(CampoLimites.limite, id: alimentacao.id);
      expect(pendencia?.mensagem, 'Informe um valor maior que zero');
      expect(pendencia?.bloqueia, isTrue);
      expect(vm.pendenciaDe(CampoLimites.limite, id: transporte.id), isNull);

      vm
        ..alterarLimite(alimentacao.id, _d('10'), vazio: false)
        ..alterarLimite(transporte.id, null, vazio: false);
      expect(
        vm.pendenciaDe(CampoLimites.limite, id: transporte.id)?.mensagem,
        'Valor inválido',
      );
      expect(vm.bloqueioDe(AcaoLimites.salvar)?.id, transporte.id);

      await vm.salvar.execute();

      expect((vm.salvar.result! as Ok<bool>).value, isFalse);
      expect(await gravados(), isEmpty);
    },
  );

  test('mais de 2 casas bloqueia', () async {
    final vm = await criarVm()
      ..alterarLimite(alimentacao.id, _d('10.555'), vazio: false);
    expect(
      vm.pendenciaDe(CampoLimites.limite, id: alimentacao.id)?.mensagem,
      'Use no máximo 2 casas decimais',
    );
  });

  test('o alerta que o novo limite gera vai na mensagem', () async {
    await criarLancamentos(db, conta.sessao, orcamento: servico).registrar(
      tipo: TipoLancamento.despesa,
      categoriaId: alimentacao.id,
      valor: _d('90'),
      data: DateTime(2026, 12, 2),
    );
    final vm = await criarVm()
      ..alterarLimite(alimentacao.id, _d('100'), vazio: false)
      ..alterarLimite(transporte.id, _d('900'), vazio: false);

    await vm.salvar.execute();

    expect(
      vm.mensagemDeSucesso,
      'Limites salvos. Alimentação atingiu 80% do limite.',
    );
  });
}
