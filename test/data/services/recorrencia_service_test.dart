import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_da_recorrencia.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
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
  late RecorrenciaService servico;
  late int ana;
  late Categoria alimentacao;
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = criarRecorrencias(db, conta.sessao);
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

  Future<int> cadastrar({
    final TipoLancamento tipo = TipoLancamento.despesa,
    final int? categoriaId,
    final String descricao = 'Aluguel',
    final String valor = '100',
    final Periodicidade periodicidade = Periodicidade.mensal,
    final DateTime? inicio,
  }) => servico.cadastrar(
    tipo: tipo,
    categoriaId: categoriaId ?? alimentacao.id,
    descricao: descricao,
    valor: Decimal.parse(valor),
    periodicidade: periodicidade,
    dataInicio: inicio ?? DateTime(2026, 9, 1),
  );

  Matcher falhaCom(final String mensagem) => throwsA(
    isA<FalhaDaRecorrencia>().having(mensagemDeErro, 'mensagem', mensagem),
  );

  Future<List<OcorrenciaRecorrencia>> ocorrencias() =>
      db.select(db.ocorrenciasRecorrencia).get();

  group('cadastrar', () {
    test('grava com a data sem hora e ativa', () async {
      await cadastrar(inicio: DateTime(2026, 9, 1, 10, 15));
      final gravada = (await servico.listar()).single;
      expect(gravada.recorrencia.dataInicio, DateTime(2026, 9, 1));
      expect(gravada.recorrencia.ativa, isTrue);
      expect(gravada.categoria.nome, 'Alimentação');
    });

    test('valor, descrição e categoria inválidos são recusados', () async {
      await expectLater(
        cadastrar(valor: '0'),
        falhaCom('Informe um valor maior que zero'),
      );
      await expectLater(
        cadastrar(descricao: '  '),
        falhaCom('Informe a descrição'),
      );
      await expectLater(
        cadastrar(descricao: 'a' * 141),
        falhaCom('Descrição longa demais'),
      );
      await expectLater(
        cadastrar(categoriaId: salario.id),
        falhaCom('Escolha uma categoria de despesa'),
      );
      await desativar(db, alimentacao.id);
      await expectLater(cadastrar(), falhaCom('Esta categoria está desativada'));
      expect(await servico.listar(), isEmpty);
    });
  });

  group('pendentes', () {
    test('gera as datas até hoje uma vez só', () async {
      await cadastrar();

      final primeira = await servico.pendentes();
      final segunda = await servico.pendentes();

      expect(
        primeira.map((final p) => p.ocorrencia.dataPrevista),
        [
          DateTime(2026, 9, 1),
          DateTime(2026, 10, 1),
          DateTime(2026, 11, 1),
          DateTime(2026, 12, 1),
        ],
      );
      expect(segunda, hasLength(4));
      expect(await ocorrencias(), hasLength(4));
    });

    test('encerrada não gera novas e mantém as já geradas', () async {
      final id = await cadastrar();
      final emOutubro = criarRecorrencias(
        db,
        conta.sessao,
        agora: () => DateTime(2026, 10, 15),
      );
      expect(await emOutubro.pendentes(), hasLength(2));

      await servico.encerrar(id);

      expect(await servico.pendentes(), hasLength(2));
      expect((await servico.listar()).single.recorrencia.ativa, isFalse);
    });

    test('início no futuro ainda não gera', () async {
      await cadastrar(inicio: DateTime(2026, 12, 2));
      expect(await servico.pendentes(), isEmpty);
    });
  });

  group('confirmar', () {
    test('cria o lançamento com o valor e a data ajustados e liga a '
        'ocorrência', () async {
      await cadastrar();
      final pendente = (await servico.pendentes()).first;

      await servico.confirmar(
        pendente.ocorrencia.id,
        valor: Decimal.parse('95.50'),
        data: DateTime(2026, 9, 3, 18),
      );

      final lancamento = (await db.select(db.lancamentos).get()).single;
      expect(lancamento.valor, Decimal.parse('95.50'));
      expect(lancamento.dataLancamento, DateTime(2026, 9, 3));
      expect(lancamento.descricao, 'Aluguel');
      expect(lancamento.categoriaId, alimentacao.id);
      final ocorrencia = (await ocorrencias()).firstWhere(
        (final o) => o.id == pendente.ocorrencia.id,
      );
      expect(ocorrencia.status, StatusOcorrencia.confirmada);
      expect(ocorrencia.lancamentoId, lancamento.id);
      expect(await servico.pendentes(), hasLength(3));
    });

    test('duas vezes falha e não duplica o lançamento', () async {
      await cadastrar();
      final id = (await servico.pendentes()).first.ocorrencia.id;
      await servico.confirmar(id, valor: Decimal.ten, data: DateTime(2026, 9));

      await expectLater(
        servico.confirmar(id, valor: Decimal.ten, data: DateTime(2026, 9)),
        falhaCom('Esta ocorrência já foi tratada'),
      );
      expect(await db.select(db.lancamentos).get(), hasLength(1));
    });

    test('valor zero é recusado', () async {
      await cadastrar();
      final id = (await servico.pendentes()).first.ocorrencia.id;
      await expectLater(
        servico.confirmar(id, valor: Decimal.zero, data: DateTime(2026, 9)),
        falhaCom('Informe um valor maior que zero'),
      );
      expect(await db.select(db.lancamentos).get(), isEmpty);
    });

    test('despesa que passa de 80% do limite gera o alerta', () async {
      await criarOrcamento(db, conta.sessao).definirLimites(
        DateTime(2026, 12),
        {alimentacao.id: Decimal.fromInt(100)},
      );
      await cadastrar(inicio: DateTime(2026, 12, 1));
      final id = (await servico.pendentes()).single.ocorrencia.id;

      final alertas = await servico.confirmar(
        id,
        valor: Decimal.fromInt(85),
        data: DateTime(2026, 12, 1),
      );

      expect(
        alertas,
        contains((categoria: 'Alimentação', faixa: FaixaAlerta.oitenta)),
      );
    });

    test('receita não verifica limites', () async {
      await cadastrar(
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        inicio: DateTime(2026, 12, 1),
      );
      final id = (await servico.pendentes()).single.ocorrencia.id;
      final alertas = await servico.confirmar(
        id,
        valor: Decimal.fromInt(3000),
        data: DateTime(2026, 12, 1),
      );
      expect(alertas, isEmpty);
    });

    test('excluir o lançamento gerado mantém a ocorrência confirmada', () async {
      await cadastrar(inicio: DateTime(2026, 12, 1));
      final id = (await servico.pendentes()).single.ocorrencia.id;
      await servico.confirmar(id, valor: Decimal.ten, data: DateTime(2026, 12));
      final lancamento = (await db.select(db.lancamentos).get()).single;

      await criarLancamentos(db, conta.sessao).excluir(lancamento.id);

      final ocorrencia = (await ocorrencias()).single;
      expect(ocorrencia.status, StatusOcorrencia.confirmada);
      expect(ocorrencia.lancamentoId, isNull);
      expect(await servico.pendentes(), isEmpty);
    });
  });

  test('ignorar marca sem criar lançamento', () async {
    await cadastrar();
    final id = (await servico.pendentes()).first.ocorrencia.id;

    await servico.ignorar(id);

    expect(await db.select(db.lancamentos).get(), isEmpty);
    expect(
      (await ocorrencias()).firstWhere((final o) => o.id == id).status,
      StatusOcorrencia.ignorada,
    );
    expect(await servico.pendentes(), hasLength(3));
    await expectLater(
      servico.confirmar(id, valor: Decimal.ten, data: DateTime(2026, 9)),
      falhaCom('Esta ocorrência já foi tratada'),
    );
  });

  test('cada usuário só vê e trata as suas', () async {
    final recorrenciaDaAna = await cadastrar();
    final daAna = (await servico.pendentes()).first.ocorrencia.id;

    await cadastrarUsuario(conta, 'bia@exemplo.com');

    expect(await servico.listar(), isEmpty);
    expect(await servico.pendentes(), isEmpty);
    await expectLater(
      servico.confirmar(daAna, valor: Decimal.ten, data: DateTime(2026, 9)),
      falhaCom('Ocorrência não encontrada'),
    );
    await expectLater(servico.ignorar(daAna), falhaCom('Ocorrência não encontrada'));
    await expectLater(
      servico.encerrar(recorrenciaDaAna),
      falhaCom('Recorrência não encontrada'),
    );

    await conta.sessao.iniciar(ana);
    expect(await servico.pendentes(), hasLength(4));
    expect((await servico.listar()).single.recorrencia.ativa, isTrue);
  });
}
