import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/main.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio/conta.dart';
import 'apoio/lancamentos.dart';
import 'apoio/telas.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db, demo: true);
    registrarTelas(db, conta);
  });
  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

  Future<void> conferirDiretrizes(final WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  }

  Future<GoRouter> abrirApp(
    final WidgetTester tester,
    final Brightness brilho,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = brilho;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final router = criarRouter(sessao: conta.sessao);
    await tester.pumpWidget(App(router: router));
    await tester.pumpAndSettle();
    return router;
  }

  Future<({int lancamento, int meta})> prepararDemo(
    final WidgetTester tester,
  ) async {
    final ids = await tester.runAsync(() async {
      final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
      final metas = MetaService(dao: db.metaDao, sessao: conta.sessao);
      final meta = await metas.criar(
        titulo: 'Reformar a cozinha',
        valorAlvo: Decimal.parse('5000'),
        prazo: DateTime(2027, 6, 30),
      );
      await metas.registrarAporte(
        meta,
        valor: Decimal.parse('1200'),
        data: DateTime(2026, 11, 10),
      );
      await criarRecorrencias(db, conta.sessao).cadastrar(
        tipo: TipoLancamento.despesa,
        categoriaId: (await categoria(
          db,
          ana,
          'Moradia',
          TipoLancamento.despesa,
        )).id,
        descricao: 'Aluguel',
        valor: Decimal.parse('1200'),
        periodicidade: Periodicidade.mensal,
        dataInicio: DateTime(2026, 10, 1),
      );
      final historico = await criarLancamentos(db, conta.sessao).historico();
      return (lancamento: historico.first.lancamento.id, meta: meta);
    });
    return ids!;
  }

  for (final brilho in Brightness.values) {
    group('tema ${brilho.name}', () {
      for (final rota in [Rotas.entrar, Rotas.cadastro]) {
        testWidgets('sem sessão, $rota', (final tester) async {
          final semantica = tester.ensureSemantics();
          final router = await abrirApp(tester, brilho);
          router.go(rota);
          await tester.pumpAndSettle();

          await conferirDiretrizes(tester);
          semantica.dispose();
        });
      }

      final telas = <String, String Function(({int lancamento, int meta}))>{
        'Painel': (_) => Rotas.painel,
        'Lançamentos': (_) => Rotas.lancamentos,
        'Novo lançamento': (_) => Rotas.novoLancamento,
        'Editar lançamento': (final ids) => Rotas.lancamento(ids.lancamento),
        'Orçamento': (_) => Rotas.orcamento,
        'Limites do mês': (_) => Rotas.limites(DateTime(2026, 12)),
        'Metas': (_) => Rotas.metas,
        'Nova meta': (_) => Rotas.novaMeta,
        'Meta': (final ids) => Rotas.meta(ids.meta),
        'Mais': (_) => Rotas.mais,
        'Categorias': (_) => Rotas.categorias,
        'Nova categoria': (_) => Rotas.novaCategoria(TipoLancamento.despesa),
        'Recorrências': (_) => Rotas.recorrencias,
        'Nova recorrência': (_) => Rotas.novaRecorrencia,
        'Pendências': (_) => Rotas.pendencias,
        'Análise de gastos': (_) => Rotas.analise,
      };
      for (final MapEntry(key: tela, value: rota) in telas.entries) {
        testWidgets('com dados de exemplo, $tela', (final tester) async {
          final semantica = tester.ensureSemantics();
          final ids = await prepararDemo(tester);
          final router = await abrirApp(tester, brilho);
          router.go(rota(ids));
          await tester.pumpAndSettle();

          await conferirDiretrizes(tester);
          semantica.dispose();
        });
      }

      testWidgets('marcas de validação do novo lançamento', (
        final tester,
      ) async {
        final semantica = tester.ensureSemantics();
        await prepararDemo(tester);
        final router = await abrirApp(tester, brilho);
        router.go(Rotas.novoLancamento);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
        await tester.pumpAndSettle();
        expect(find.text('Informe o valor'), findsOneWidget);

        await conferirDiretrizes(tester);
        semantica.dispose();
      });
    });
  }
}
