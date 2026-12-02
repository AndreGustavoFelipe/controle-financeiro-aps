import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_do_lancamento.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apoio/conta.dart';
import '../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;
  late LancamentoService servico;
  late int ana;
  late Categoria alimentacao;
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = criarLancamentos(db, conta.sessao);
    ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    salario = await categoria(db, ana, 'Salário', TipoLancamento.receita);
  });
  tearDown(() => db.close());

  Future<LancamentoRegistrado> registrar({
    final TipoLancamento tipo = TipoLancamento.despesa,
    final int? categoriaId,
    final String valor = '10',
    final DateTime? data,
    final String? descricao,
  }) => servico.registrar(
    tipo: tipo,
    categoriaId: categoriaId ?? alimentacao.id,
    valor: Decimal.parse(valor),
    data: data ?? DateTime(2026, 12, 1),
    descricao: descricao,
  );

  Matcher falhaCom(final String mensagem) => throwsA(
    isA<FalhaDoLancamento>().having(mensagemDeErro, 'mensagem', mensagem),
  );

  Future<List<Lancamento>> gravados() => db.select(db.lancamentos).get();

  group('valor (RN01)', () {
    test('zero e negativo são recusados', () async {
      await expectLater(
        registrar(valor: '0'),
        falhaCom('Informe um valor maior que zero'),
      );
      await expectLater(
        registrar(valor: '-5'),
        falhaCom('Informe um valor maior que zero'),
      );
      expect(await gravados(), isEmpty);
    });

    test('três casas decimais e acima do máximo são recusados', () async {
      await expectLater(
        registrar(valor: '10.555'),
        falhaCom('Use no máximo 2 casas decimais'),
      );
      await expectLater(
        registrar(valor: '10000000000'),
        falhaCom('Valor acima do máximo permitido'),
      );
      expect(await gravados(), isEmpty);
    });

    test('o máximo exato é aceito', () async {
      await registrar(valor: '9999999999.99');
      expect((await gravados()).single.valor, Decimal.parse('9999999999.99'));
    });
  });

  group('categoria (RN02)', () {
    test('de outro usuário é recusada', () async {
      await cadastrarUsuario(conta, 'bia@exemplo.com');
      await expectLater(registrar(), falhaCom('Categoria não encontrada'));
      expect(await gravados(), isEmpty);
    });

    test('inativa é recusada', () async {
      await desativar(db, alimentacao.id);
      await expectLater(
        registrar(),
        falhaCom('Esta categoria está desativada'),
      );
      expect(await gravados(), isEmpty);
    });

    test('de outro tipo é recusada', () async {
      await expectLater(
        registrar(categoriaId: salario.id),
        falhaCom('Escolha uma categoria de despesa'),
      );
      await expectLater(
        registrar(tipo: TipoLancamento.receita),
        falhaCom('Escolha uma categoria de receita'),
      );
      expect(await gravados(), isEmpty);
    });
  });

  test('grava a data sem hora e a descrição vazia como nula', () async {
    final registrado = await registrar(
      data: DateTime(2026, 12, 25, 18, 45),
      descricao: '   ',
    );
    final lancamento = (await gravados()).single;
    expect(lancamento.id, registrado.id);
    expect(lancamento.usuarioId, ana);
    expect(lancamento.dataLancamento, DateTime(2026, 12, 25));
    expect(lancamento.descricao, isNull);

    await registrar(descricao: '  Mercado  ');
    expect((await gravados()).last.descricao, 'Mercado');
  });

  test('o histórico vem por data e depois por id, decrescentes', () async {
    final primeiro = await registrar(data: DateTime(2026, 11, 30));
    final segundo = await registrar(data: DateTime(2026, 12, 2));
    final terceiro = await registrar(
      tipo: TipoLancamento.receita,
      categoriaId: salario.id,
      data: DateTime(2026, 12, 2),
    );

    final historico = await servico.historico();

    expect(historico.map((final item) => item.lancamento.id), [
      terceiro.id,
      segundo.id,
      primeiro.id,
    ]);
    expect(historico.first.categoria.nome, 'Salário');
  });

  test('cada usuário vê só os próprios lançamentos', () async {
    await registrar();
    final bia = await cadastrarUsuario(conta, 'bia@exemplo.com');
    expect(await servico.historico(), isEmpty);

    final mercado = await categoria(
      db,
      bia,
      'Alimentação',
      TipoLancamento.despesa,
    );
    await registrar(categoriaId: mercado.id, valor: '7');
    final daBia = await servico.historico();
    expect(daBia.single.lancamento.usuarioId, bia);

    await conta.sessao.iniciar(ana);
    final daAna = await servico.historico();
    expect(daAna.single.lancamento.usuarioId, ana);
  });

  group('editar (RF07)', () {
    Future<List<AlertaDoMes>> editar(
      final int id, {
      final TipoLancamento tipo = TipoLancamento.despesa,
      final int? categoriaId,
      final String valor = '10',
      final DateTime? data,
      final String? descricao,
    }) => servico.editar(
      id,
      tipo: tipo,
      categoriaId: categoriaId ?? alimentacao.id,
      valor: Decimal.parse(valor),
      data: data ?? DateTime(2026, 12, 1),
      descricao: descricao,
    );

    test('grava os campos novos, com a data sem hora', () async {
      final registrado = await registrar(descricao: 'Feira');

      await editar(
        registrado.id,
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        valor: '99.9',
        data: DateTime(2026, 11, 3, 10),
        descricao: '  ',
      );

      final lancamento = (await gravados()).single;
      expect(lancamento.categoriaId, salario.id);
      expect(lancamento.valor, Decimal.parse('99.9'));
      expect(lancamento.dataLancamento, DateTime(2026, 11, 3));
      expect(lancamento.descricao, isNull);
    });

    test('mantém a categoria atual mesmo desativada', () async {
      final registrado = await registrar();
      await desativar(db, alimentacao.id);

      await editar(registrado.id, valor: '25');

      expect((await gravados()).single.valor, Decimal.parse('25'));
    });

    test('não troca para uma categoria desativada', () async {
      final transporte = await categoria(
        db,
        ana,
        'Transporte',
        TipoLancamento.despesa,
      );
      final registrado = await registrar();
      await desativar(db, transporte.id);

      await expectLater(
        editar(registrado.id, categoriaId: transporte.id),
        falhaCom('Esta categoria está desativada'),
      );
      expect((await gravados()).single.categoriaId, alimentacao.id);
    });

    test('segue as regras do registro (RN01, RN02)', () async {
      final registrado = await registrar();
      await expectLater(
        editar(registrado.id, valor: '0'),
        falhaCom('Informe um valor maior que zero'),
      );
      await expectLater(
        editar(registrado.id, categoriaId: salario.id),
        falhaCom('Escolha uma categoria de despesa'),
      );
      expect((await gravados()).single.valor, Decimal.parse('10'));
    });

    test('o lançamento de outro usuário não é encontrado', () async {
      final registrado = await registrar();
      await cadastrarUsuario(conta, 'bia@exemplo.com');

      await expectLater(
        editar(registrado.id),
        falhaCom('Lançamento não encontrado'),
      );
      await expectLater(
        servico.excluir(registrado.id),
        falhaCom('Lançamento não encontrado'),
      );
      expect(await gravados(), hasLength(1));
    });
  });

  test('excluir apaga só o lançamento escolhido (RF08)', () async {
    final primeiro = await registrar();
    final segundo = await registrar(valor: '20');

    await servico.excluir(primeiro.id);

    expect((await gravados()).single.id, segundo.id);
  });

  group('limites (UC09)', () {
    late OrcamentoService orcamento;
    final dezembro = DateTime(2026, 12);
    final novembro = DateTime(2026, 11);

    setUp(() async {
      orcamento = criarOrcamento(db, conta.sessao);
      servico = criarLancamentos(db, conta.sessao, orcamento: orcamento);
      for (final mes in [novembro, dezembro]) {
        await orcamento.definirLimites(mes, {
          alimentacao.id: Decimal.parse('100'),
        });
      }
    });

    Future<Set<(int?, FaixaAlerta)>> alertas(final DateTime mes) async => {
      for (final alerta in await db.alertaDao.doMes(ana, mes))
        (alerta.categoriaId, alerta.faixa),
    };

    test('excluir a despesa que levou a 100% remove os alertas', () async {
      await registrar(valor: '50');
      final estouro = await registrar(valor: '60');
      expect(await alertas(dezembro), hasLength(4));

      await servico.excluir(estouro.id);

      expect(await alertas(dezembro), isEmpty);
    });

    test('a edição que troca o mês recalcula os dois', () async {
      final registrado = await registrar(valor: '85');
      expect(await alertas(dezembro), {
        (alimentacao.id, FaixaAlerta.oitenta),
        (null, FaixaAlerta.oitenta),
      });

      final novos = await servico.editar(
        registrado.id,
        tipo: TipoLancamento.despesa,
        categoriaId: alimentacao.id,
        valor: Decimal.parse('85'),
        data: DateTime(2026, 11, 20),
      );

      expect(await alertas(dezembro), isEmpty);
      expect(await alertas(novembro), {
        (alimentacao.id, FaixaAlerta.oitenta),
        (null, FaixaAlerta.oitenta),
      });
      expect(novos, hasLength(2));
    });

    test('a despesa que vira receita tira os alertas do mês', () async {
      final registrado = await registrar(valor: '85');

      await servico.editar(
        registrado.id,
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        valor: Decimal.parse('85'),
        data: DateTime(2026, 12, 1),
      );

      expect(await alertas(dezembro), isEmpty);
    });
  });

  group('filtros do histórico (RF10, RF11)', () {
    late Categoria transporte;
    late Map<String, int> ids;

    setUp(() async {
      transporte = await categoria(
        db,
        ana,
        'Transporte',
        TipoLancamento.despesa,
      );
      ids = {
        'antes': (await registrar(data: DateTime(2026, 10, 31))).id,
        'inicio': (await registrar(data: DateTime(2026, 11))).id,
        'meio': (await registrar(
          categoriaId: transporte.id,
          data: DateTime(2026, 11, 15),
        )).id,
        'fim': (await registrar(data: DateTime(2026, 11, 30))).id,
        'depois': (await registrar(
          categoriaId: transporte.id,
          data: DateTime(2026, 12),
        )).id,
      };
    });

    Future<List<int>> filtrar({
      final DateTime? de,
      final DateTime? ate,
      final int? categoriaId,
    }) async => [
      for (final item in await servico.historico(
        de: de,
        ate: ate,
        categoriaId: categoriaId,
      ))
        item.lancamento.id,
    ];

    test('sem filtro vem tudo', () async {
      expect(await filtrar(), hasLength(5));
    });

    test('o período inclui o primeiro e o último dia', () async {
      expect(
        await filtrar(
          de: DateTime(2026, 11, 1, 23),
          ate: DateTime(2026, 11, 30),
        ),
        [ids['fim'], ids['meio'], ids['inicio']],
      );
    });

    test('por categoria, inclusive desativada', () async {
      await desativar(db, transporte.id);
      expect(await filtrar(categoriaId: transporte.id), [
        ids['depois'],
        ids['meio'],
      ]);
      expect(
        (await servico.todasAsCategorias()).map((final c) => c.id),
        contains(transporte.id),
      );
    });

    test('período e categoria juntos', () async {
      expect(
        await filtrar(
          de: DateTime(2026, 11),
          ate: DateTime(2026, 11, 30),
          categoriaId: alimentacao.id,
        ),
        [ids['fim'], ids['inicio']],
      );
    });
  });

  test('as categorias ativas vêm por tipo, sem as desativadas', () async {
    await desativar(db, alimentacao.id);

    final ativas = await servico.categoriasAtivas();

    final despesas = ativas[TipoLancamento.despesa]!;
    expect(despesas.map((final c) => c.nome), isNot(contains('Alimentação')));
    expect(
      despesas.every((final c) => c.tipo == TipoLancamento.despesa),
      isTrue,
    );
    expect(
      ativas[TipoLancamento.receita]!.map((final c) => c.nome),
      contains('Salário'),
    );
  });
}
