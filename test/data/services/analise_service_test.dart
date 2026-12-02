import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apoio/conta.dart';
import '../../apoio/lancamentos.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  late AppDatabase db;
  late Conta conta;
  late OrcamentoService orcamento;
  late LancamentoService lancamentos;
  late Categoria alimentacao;
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    orcamento = criarOrcamento(db, conta.sessao);
    lancamentos = criarLancamentos(db, conta.sessao, orcamento: orcamento);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    salario = await categoria(db, ana, 'Salário', TipoLancamento.receita);
  });
  tearDown(() => db.close());

  Future<void> receita(final String valor, final DateTime data) =>
      lancamentos.registrar(
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        valor: _d(valor),
        data: data,
      );

  Future<void> despesa(final String valor, final DateTime data) =>
      lancamentos.registrar(
        tipo: TipoLancamento.despesa,
        categoriaId: alimentacao.id,
        valor: _d(valor),
        data: data,
      );

  AnaliseService analise({final DateTime? hoje}) =>
      criarAnalise(db, conta.sessao, agora: hoje == null ? null : () => hoje);

  test('o saldo conta até hoje, inclusive, e ignora a data futura', () async {
    await receita('1000', DateTime(2026, 11, 5));
    await despesa('200', DateTime(2026, 12, 1));
    await despesa('50', DateTime(2026, 12, 2));
    await receita('500', DateTime(2027, 1, 5));

    final painel = await analise().painel(DateTime(2026, 12));

    expect(painel.saldo, _d('800'));
  });

  test('os totais do mês vão pela data, inclusive a futura do mês', () async {
    await receita('3000', DateTime(2026, 12, 5));
    await despesa('120.50', DateTime(2026, 12));
    await despesa('79.50', DateTime(2026, 12, 31));
    await despesa('999', DateTime(2026, 11, 30));
    await receita('999', DateTime(2027));

    final painel = await analise().painel(DateTime(2026, 12, 17));

    expect(painel.receitas, _d('3000'));
    expect(painel.despesas, _d('200'));
    expect(painel.semLancamentos, isFalse);
  });

  test('mês sem lançamento: totais zerados e o saldo de hoje', () async {
    await receita('100', DateTime(2026, 11, 10));

    final painel = await analise().painel(DateTime(2026, 10));

    expect(painel.semLancamentos, isTrue);
    expect(painel.receitas, Decimal.zero);
    expect(painel.despesas, Decimal.zero);
    expect(painel.saldo, _d('100'));
    expect(painel.alertas, 0);
  });

  test('virada de ano: dezembro e janeiro não se misturam', () async {
    await despesa('10', DateTime(2026, 12, 31));
    await despesa('20', DateTime(2027));
    await receita('40', DateTime(2027, 1, 31));
    final servico = analise(hoje: DateTime(2027, 1, 1, 9));

    final dezembro = await servico.painel(DateTime(2026, 12));
    final janeiro = await servico.painel(DateTime(2027));

    expect(dezembro.despesas, _d('10'));
    expect(dezembro.receitas, Decimal.zero);
    expect(janeiro.despesas, _d('20'));
    expect(janeiro.receitas, _d('40'));
    expect(janeiro.saldo, _d('-30'));
  });

  test('conta os alertas do mês', () async {
    await orcamento.definirLimites(DateTime(2026, 12), {
      alimentacao.id: _d('100'),
    });
    await despesa('85', DateTime(2026, 12, 1));

    final servico = analise();
    expect((await servico.painel(DateTime(2026, 12))).alertas, 2);
    expect((await servico.painel(DateTime(2026, 11))).alertas, 0);
  });

  test('só os lançamentos de quem está logado', () async {
    await receita('100', DateTime(2026, 12));
    await conta.sessao.encerrar();
    await cadastrarUsuario(conta, 'bia@exemplo.com');

    final painel = await analise().painel(DateTime(2026, 12));

    expect(painel.saldo, Decimal.zero);
    expect(painel.semLancamentos, isTrue);
  });

  group('por categoria', () {
    late Categoria transporte;
    late Categoria lazer;

    setUp(() async {
      final ana = conta.sessao.usuarioId;
      transporte = await categoria(
        db,
        ana,
        'Transporte',
        TipoLancamento.despesa,
      );
      lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);
    });

    Future<void> gasto(
      final Categoria categoria,
      final String valor,
      final DateTime data,
    ) => lancamentos.registrar(
      tipo: TipoLancamento.despesa,
      categoriaId: categoria.id,
      valor: _d(valor),
      data: data,
    );

    test('o painel traz as despesas do mês por categoria, a maior '
        'primeiro', () async {
      await gasto(transporte, '30', DateTime(2026, 12, 2));
      await gasto(alimentacao, '50', DateTime(2026, 12, 3));
      await gasto(alimentacao, '20', DateTime(2026, 12, 4));
      await gasto(lazer, '999', DateTime(2026, 11, 30));
      await receita('1000', DateTime(2026, 12, 5));

      final painel = await analise().painel(DateTime(2026, 12));

      expect(painel.despesasPorCategoria, [
        (categoria: 'Alimentação', valor: _d('70'), percentual: _d('70')),
        (categoria: 'Transporte', valor: _d('30'), percentual: _d('30')),
      ]);
    });

    test('a comparação mostra atual, anterior e variação; sem gasto no '
        'anterior, sem base', () async {
      await gasto(alimentacao, '125', DateTime(2026, 12, 1));
      await gasto(alimentacao, '100', DateTime(2026, 11, 10));
      await gasto(transporte, '80', DateTime(2026, 12, 2));
      await gasto(lazer, '40', DateTime(2026, 11, 20));
      await gasto(lazer, '500', DateTime(2026, 10, 20));
      await receita('3000', DateTime(2026, 12, 5));

      final comparacao = await analise().comparacao(DateTime(2026, 12));

      expect(comparacao, [
        (
          categoria: 'Alimentação',
          atual: _d('125'),
          anterior: _d('100'),
          variacao: _d('25'),
        ),
        (
          categoria: 'Transporte',
          atual: _d('80'),
          anterior: Decimal.zero,
          variacao: null,
        ),
        (
          categoria: 'Lazer',
          atual: Decimal.zero,
          anterior: _d('40'),
          variacao: _d('-100'),
        ),
      ]);
    });

    test('janeiro compara com dezembro do ano anterior', () async {
      await gasto(alimentacao, '50', DateTime(2027, 1, 10));
      await gasto(alimentacao, '100', DateTime(2026, 12, 31));
      await gasto(alimentacao, '999', DateTime(2026, 1, 10));

      final comparacao = await analise().comparacao(DateTime(2027));

      expect(comparacao.single.atual, _d('50'));
      expect(comparacao.single.anterior, _d('100'));
      expect(comparacao.single.variacao, _d('-50'));
    });

    test('a categoria desativada continua na comparação', () async {
      await gasto(lazer, '40', DateTime(2026, 12, 1));
      await desativar(db, lazer.id);

      final comparacao = await analise().comparacao(DateTime(2026, 12));

      expect(comparacao.single.categoria, 'Lazer');
    });
  });

  test('a evolução traz 6 meses, do mais antigo ao pedido, inclusive os '
      'vazios', () async {
    await receita('1000', DateTime(2026, 7, 1));
    await despesa('200', DateTime(2026, 7, 31));
    await despesa('50', DateTime(2026, 12, 31));
    await despesa('999', DateTime(2026, 6, 30));
    await receita('999', DateTime(2027));

    final evolucao = await analise().evolucao(DateTime(2026, 12, 20));

    expect(evolucao.map((final m) => m.mes), [
      DateTime(2026, 7),
      DateTime(2026, 8),
      DateTime(2026, 9),
      DateTime(2026, 10),
      DateTime(2026, 11),
      DateTime(2026, 12),
    ]);
    expect(evolucao.first.receitas, _d('1000'));
    expect(evolucao.first.despesas, _d('200'));
    for (final vazio in evolucao.sublist(1, 5)) {
      expect(vazio.receitas, Decimal.zero);
      expect(vazio.despesas, Decimal.zero);
    }
    expect(evolucao.last.receitas, Decimal.zero);
    expect(evolucao.last.despesas, _d('50'));
  });
}
