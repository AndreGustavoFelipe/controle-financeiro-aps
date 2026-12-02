import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_da_meta.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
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
  late MetaService servico;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = MetaService(dao: db.metaDao, sessao: conta.sessao);
    await cadastrarUsuario(conta, 'ana@exemplo.com');
  });
  tearDown(() => db.close());

  Decimal d(final String valor) => Decimal.parse(valor);

  Future<int> criar({
    final String titulo = 'Reformar a cozinha',
    final String valorAlvo = '200',
    final DateTime? prazo,
  }) => servico.criar(titulo: titulo, valorAlvo: d(valorAlvo), prazo: prazo);

  Matcher falhaCom(final String mensagem) =>
      throwsA(isA<FalhaDaMeta>().having(mensagemDeErro, 'mensagem', mensagem));

  group('criar', () {
    test('grava com o prazo sem hora, ou sem prazo', () async {
      await criar(titulo: '  Viagem ', prazo: DateTime(2027, 6, 30, 18));
      await criar(titulo: 'Reserva');
      final metas = await servico.listar();
      expect(metas.map((final m) => m.meta.titulo), ['Reserva', 'Viagem']);
      expect(metas.first.meta.prazo, isNull);
      expect(metas.last.meta.prazo, DateTime(2027, 6, 30));
    });

    test('valor-alvo e título inválidos são recusados', () async {
      await expectLater(
        criar(valorAlvo: '0'),
        falhaCom('Informe um valor maior que zero'),
      );
      await expectLater(
        criar(valorAlvo: '-5'),
        falhaCom('Informe um valor maior que zero'),
      );
      await expectLater(
        criar(valorAlvo: '10.555'),
        falhaCom('Use no máximo 2 casas decimais'),
      );
      await expectLater(criar(titulo: '  '), falhaCom('Informe o título'));
      await expectLater(
        criar(titulo: 'x' * 101),
        falhaCom('Título longo demais'),
      );
      expect(await servico.listar(), isEmpty);
    });
  });

  group('aportes', () {
    test('o progresso vai de 0 a 50, 100 e 120', () async {
      final id = await criar();
      Future<Decimal> percentual() async =>
          (await servico.listar()).single.percentual;

      expect(await percentual(), d('0'));
      await servico.registrarAporte(id, valor: d('100'), data: agoraFixo);
      expect(await percentual(), d('50'));
      await servico.registrarAporte(id, valor: d('100'), data: agoraFixo);
      expect(await percentual(), d('100'));
      await servico.registrarAporte(id, valor: d('40'), data: agoraFixo);
      final meta = (await servico.listar()).single;
      expect(meta.percentual, d('120'));
      expect(meta.acumulado, d('240'));
    });

    test('aporte sem valor positivo é recusado', () async {
      final id = await criar();
      await expectLater(
        servico.registrarAporte(id, valor: d('0'), data: agoraFixo),
        falhaCom('Informe um valor maior que zero'),
      );
      expect((await servico.detalhe(id)).aportes, isEmpty);
    });

    test('o detalhe traz os aportes do mais recente ao mais antigo', () async {
      final id = await criar();
      await servico.registrarAporte(
        id,
        valor: d('10'),
        data: DateTime(2026, 10, 5, 9),
      );
      await servico.registrarAporte(
        id,
        valor: d('20'),
        data: DateTime(2026, 11, 5),
      );
      final detalhe = await servico.detalhe(id);
      expect(detalhe.aportes.map((final a) => a.valor), [d('20'), d('10')]);
      expect(detalhe.aportes.last.dataAporte, DateTime(2026, 10, 5));
      expect(detalhe.acumulado, d('30'));
      expect(detalhe.percentual, d('15'));
    });

    test('meta de outro usuário não aceita aporte nem aparece', () async {
      final daAna = await criar();
      await cadastrarUsuario(conta, 'bia@exemplo.com');

      await expectLater(
        servico.registrarAporte(daAna, valor: d('10'), data: agoraFixo),
        falhaCom('Meta não encontrada'),
      );
      await expectLater(
        servico.detalhe(daAna),
        falhaCom('Meta não encontrada'),
      );
      expect(await servico.listar(), isEmpty);
      expect(await db.select(db.aportesMeta).get(), isEmpty);
    });

    test('aporte não vira lançamento nem muda o saldo', () async {
      final analise = criarAnalise(db, conta.sessao);
      final antes = (await analise.painel(agoraFixo)).saldo;
      final id = await criar();

      await servico.registrarAporte(id, valor: d('150'), data: agoraFixo);

      expect(await db.select(db.lancamentos).get(), isEmpty);
      expect((await analise.painel(agoraFixo)).saldo, antes);
    });
  });
}
