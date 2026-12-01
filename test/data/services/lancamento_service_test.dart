import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_do_lancamento.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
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
