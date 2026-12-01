import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_do_orcamento.dart';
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

final dezembro = DateTime(2026, 12);
final novembro = DateTime(2026, 11);

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  late AppDatabase db;
  late Conta conta;
  late OrcamentoService orcamento;
  late LancamentoService lancamentos;
  late int ana;
  late Categoria alimentacao;
  late Categoria transporte;
  late Categoria lazer;
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    orcamento = criarOrcamento(db, conta.sessao);
    lancamentos = criarLancamentos(db, conta.sessao, orcamento: orcamento);
    ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    transporte = await categoria(db, ana, 'Transporte', TipoLancamento.despesa);
    lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);
    salario = await categoria(db, ana, 'Salário', TipoLancamento.receita);
  });
  tearDown(() => db.close());

  Future<List<AlertaDoMes>> despesa(
    final Categoria categoria,
    final String valor, {
    final DateTime? data,
  }) async => (await lancamentos.registrar(
    tipo: TipoLancamento.despesa,
    categoriaId: categoria.id,
    valor: _d(valor),
    data: data ?? DateTime(2026, 12, 10),
  )).alertas;

  Future<List<AlertaDoMes>> definir(
    final Map<Categoria, String?> valores, {
    final DateTime? mes,
  }) => orcamento.definirLimites(mes ?? dezembro, {
    for (final MapEntry(key: categoria, value: valor) in valores.entries)
      categoria.id: valor == null ? null : _d(valor),
  });

  Future<List<Alerta>> alertasDe(final DateTime mes) =>
      db.alertaDao.doMes(ana, mes);

  Matcher falhaCom(final String mensagem) => throwsA(
    isA<FalhaDoOrcamento>().having(mensagemDeErro, 'mensagem', mensagem),
  );

  group('alerta da categoria (RN06)', () {
    setUp(() => definir({alimentacao: '100', transporte: '900'}));

    test('79% não gera alerta', () async {
      expect(await despesa(alimentacao, '79'), isEmpty);
      expect(await alertasDe(dezembro), isEmpty);
    });

    test('80% gera um, com o mês e a hora', () async {
      expect(await despesa(alimentacao, '80'), [
        (categoria: 'Alimentação', faixa: FaixaAlerta.oitenta),
      ]);
      final alerta = (await alertasDe(dezembro)).single;
      expect(alerta.categoriaId, alimentacao.id);
      expect(alerta.faixa, FaixaAlerta.oitenta);
      expect(alerta.competencia, dezembro);
      expect(alerta.geradoEm, agoraFixo);
    });

    test('repetir a despesa não duplica', () async {
      await despesa(alimentacao, '80');
      expect(await despesa(alimentacao, '5'), isEmpty);
      expect(await alertasDe(dezembro), hasLength(1));
    });

    test('100% gera o segundo', () async {
      await despesa(alimentacao, '80');
      expect(await despesa(alimentacao, '20'), [
        (categoria: 'Alimentação', faixa: FaixaAlerta.cem),
      ]);
      expect(
        (await alertasDe(dezembro)).map((final a) => a.faixa),
        unorderedEquals(FaixaAlerta.values),
      );
    });

    test('passar direto de 100% gera os dois de uma vez', () async {
      expect(await despesa(alimentacao, '150'), [
        (categoria: 'Alimentação', faixa: FaixaAlerta.oitenta),
        (categoria: 'Alimentação', faixa: FaixaAlerta.cem),
      ]);
    });

    test('aumentar o limite até o consumo cair a 70% remove os dois', () async {
      await despesa(alimentacao, '140');
      expect(await alertasDe(dezembro), hasLength(2));

      expect(await definir({alimentacao: '200'}), isEmpty);

      expect(await alertasDe(dezembro), isEmpty);
    });

    test('remover o limite remove o alerta e o limite', () async {
      await despesa(alimentacao, '90');

      await definir({alimentacao: null});

      expect(await alertasDe(dezembro), isEmpty);
      final limites = await db.limiteDao.doMes(ana, dezembro);
      expect(limites.single.categoriaId, transporte.id);
    });
  });

  group('alerta do total do mês', () {
    setUp(() => definir({alimentacao: '100', transporte: '100'}));

    test(
      'conta toda despesa do mês, gera e remove igual, sem duplicar',
      () async {
        expect(await despesa(lazer, '160'), [
          (categoria: null, faixa: FaixaAlerta.oitenta),
        ]);
        expect(await despesa(lazer, '10'), isEmpty);
        expect(await orcamento.verificarLimites(dezembro), isEmpty);
        expect(await alertasDe(dezembro), hasLength(1));

        expect(await despesa(lazer, '30'), [
          (categoria: null, faixa: FaixaAlerta.cem),
        ]);
        expect(
          (await alertasDe(dezembro)).where((final a) => a.categoriaId == null),
          hasLength(2),
        );

        await definir({alimentacao: '1000'});
        expect(await alertasDe(dezembro), isEmpty);
      },
    );

    test('sem nenhum limite, o alerta do total some', () async {
      await despesa(alimentacao, '90');
      await despesa(transporte, '90');
      expect(await alertasDe(dezembro), hasLength(3));

      await definir({alimentacao: null, transporte: null});

      expect(await alertasDe(dezembro), isEmpty);
    });

    test('receita não entra no gasto', () async {
      final registrada = await lancamentos.registrar(
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        valor: _d('5000'),
        data: DateTime(2026, 12, 5),
      );
      expect(registrada.alertas, isEmpty);
      expect(
        (await orcamento.acompanhamento(dezembro)).total.gasto,
        Decimal.zero,
      );
    });
  });

  test('mês diferente não interfere', () async {
    await definir({alimentacao: '100'});
    expect(
      await despesa(alimentacao, '90', data: DateTime(2026, 11, 20)),
      isEmpty,
    );
    expect(
      (await orcamento.acompanhamento(dezembro)).total.gasto,
      Decimal.zero,
    );

    expect(await definir({alimentacao: '100'}, mes: novembro), hasLength(2));
    expect(await alertasDe(dezembro), isEmpty);

    expect(await despesa(alimentacao, '85'), hasLength(2));
    expect(await alertasDe(novembro), hasLength(2));
    expect(await alertasDe(dezembro), hasLength(2));
  });

  group('definirLimites', () {
    test('valor inválido falha sem gravar nada', () async {
      await expectLater(
        definir({alimentacao: '50', transporte: '0'}),
        falhaCom('Informe um limite maior que zero'),
      );
      await expectLater(
        definir({alimentacao: '10.555'}),
        falhaCom('Use no máximo 2 casas decimais'),
      );
      await expectLater(
        definir({alimentacao: '10000000000'}),
        falhaCom('Limite acima do máximo permitido'),
      );
      expect(await db.limiteDao.doMes(ana, dezembro), isEmpty);
    });

    test('categoria de receita ou de outro usuário desfaz tudo', () async {
      await expectLater(
        definir({alimentacao: '50', salario: '10'}),
        falhaCom('Limite só vale para categoria de despesa'),
      );
      expect(await db.limiteDao.doMes(ana, dezembro), isEmpty);

      await cadastrarUsuario(conta, 'bia@exemplo.com');
      await expectLater(
        definir({alimentacao: '50'}),
        falhaCom('Categoria não encontrada'),
      );
      expect(await db.select(db.limitesOrcamento).get(), isEmpty);
    });

    test('gravar de novo troca o limite: um por categoria e mês', () async {
      await definir({alimentacao: '100'});
      await definir({alimentacao: '150'});

      final limite = (await db.limiteDao.doMes(ana, dezembro)).single;
      expect(limite.limite, _d('150'));
      expect(limite.competencia, dezembro);
    });

    test('a competência vira o dia 1 do mês', () async {
      await orcamento.definirLimites(DateTime(2026, 12, 25, 18), {
        alimentacao.id: _d('100'),
      });
      expect(await db.limiteDao.doMes(ana, dezembro), hasLength(1));
    });
  });

  test('acompanhamento por categoria, total e alertas', () async {
    await definir({alimentacao: '200', transporte: '300'});
    await despesa(alimentacao, '170');
    await despesa(lazer, '30');

    final (:categorias, :total, :alertas) = await orcamento.acompanhamento(
      DateTime(2026, 12, 31),
    );

    expect(categorias.map((final c) => c.nome), ['Alimentação', 'Transporte']);
    expect(categorias.first.consumo, (
      gasto: _d('170'),
      limite: _d('200'),
      percentual: _d('85'),
      faixa: FaixaAlerta.oitenta,
    ));
    expect(categorias.last.consumo.percentual, Decimal.zero);
    expect(categorias.last.consumo.faixa, isNull);
    expect(total, (
      gasto: _d('200'),
      limite: _d('500'),
      percentual: _d('40'),
      faixa: null,
    ));
    expect(alertas, [(categoria: 'Alimentação', faixa: FaixaAlerta.oitenta)]);
  });

  test('para definir: as despesas ativas com o limite atual', () async {
    await definir({alimentacao: '100'});
    final moradia = await categoria(db, ana, 'Moradia', TipoLancamento.despesa);
    await desativar(db, moradia.id);

    final itens = await orcamento.limitesParaDefinir(dezembro);

    final nomes = itens.map((final i) => i.categoria.nome);
    expect(nomes, contains('Alimentação'));
    expect(nomes, isNot(contains('Moradia')));
    expect(nomes, isNot(contains('Salário')));
    expect(
      itens.firstWhere((final i) => i.categoria.id == alimentacao.id).limite,
      _d('100'),
    );
    expect(
      itens.firstWhere((final i) => i.categoria.id == lazer.id).limite,
      isNull,
    );
  });
}
