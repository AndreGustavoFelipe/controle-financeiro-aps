@Tags(['visual'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/main.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/conta.dart';
import '../apoio/lancamentos.dart';
import '../apoio/telas.dart';

const _pasta = 'build/prints';

// Sem as fontes reais o teste desenha cada letra como um bloco; as do Material
// vêm no cache do SDK, ao lado do flutter_tester que roda este arquivo.
Future<void> _carregarFontes() async {
  final artefatos = File(Platform.resolvedExecutable).parent.parent.parent;
  Future<ByteData> ler(final String nome) async => ByteData.sublistView(
    await File('${artefatos.path}/material_fonts/$nome').readAsBytes(),
  );
  final roboto = FontLoader('Roboto');
  for (final peso in ['regular', 'medium', 'bold']) {
    roboto.addFont(ler('roboto-$peso.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(ler('materialicons-regular.otf'))).load();
}

void main() {
  late AppDatabase db;
  late Conta conta;
  final moldura = GlobalKey();

  setUpAll(() async {
    await _carregarFontes();
    Directory(_pasta).createSync(recursive: true);
  });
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

  Future<GoRouter> abrirApp(
    final WidgetTester tester,
    final Brightness brilho,
    final double escala,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    tester.platformDispatcher
      ..platformBrightnessTestValue = brilho
      ..textScaleFactorTestValue = escala;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final router = criarRouter(sessao: conta.sessao);
    await tester.pumpWidget(
      RepaintBoundary(
        key: moldura,
        child: App(router: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> fotografar(final WidgetTester tester, final String nome) async {
    await tester.pumpAndSettle();
    final limite =
        moldura.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final imagem = await limite.toImage();
      final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('$_pasta/$nome.png').writeAsBytes(png!.buffer.asUint8List());
    });
  }

  final telas = <String, String Function(({int lancamento, int meta}))>{
    'painel': (_) => Rotas.painel,
    'lancamentos': (_) => Rotas.lancamentos,
    'novo_lancamento': (_) => Rotas.novoLancamento,
    'editar_lancamento': (final ids) => Rotas.lancamento(ids.lancamento),
    'orcamento': (_) => Rotas.orcamento,
    'limites': (_) => Rotas.limites(DateTime(2026, 12)),
    'metas': (_) => Rotas.metas,
    'nova_meta': (_) => Rotas.novaMeta,
    'meta': (final ids) => Rotas.meta(ids.meta),
    'mais': (_) => Rotas.mais,
    'categorias': (_) => Rotas.categorias,
    'nova_categoria': (_) => Rotas.novaCategoria(TipoLancamento.despesa),
    'recorrencias': (_) => Rotas.recorrencias,
    'nova_recorrencia': (_) => Rotas.novaRecorrencia,
    'pendencias': (_) => Rotas.pendencias,
    'analise': (_) => Rotas.analise,
  };

  for (final brilho in Brightness.values) {
    final tema = brilho == Brightness.light ? 'claro' : 'escuro';
    for (final escala in [1.0, 1.3]) {
      final sufixo = escala == 1 ? tema : '${tema}_13x';

      for (final (tela, rota) in [
        ('entrar', Rotas.entrar),
        ('cadastro', Rotas.cadastro),
      ]) {
        testWidgets('${tela}_$sufixo', (final tester) async {
          final router = await abrirApp(tester, brilho, escala);
          router.go(rota);
          await fotografar(tester, '${tela}_$sufixo');
        });
      }

      for (final MapEntry(key: tela, value: rota) in telas.entries) {
        testWidgets('${tela}_$sufixo', (final tester) async {
          final ids = await prepararDemo(tester);
          final router = await abrirApp(tester, brilho, escala);
          router.go(rota(ids));
          await fotografar(tester, '${tela}_$sufixo');
        });
      }

      testWidgets('novo_lancamento_pendencias_$sufixo', (final tester) async {
        await prepararDemo(tester);
        final router = await abrirApp(tester, brilho, escala);
        router.go(Rotas.novoLancamento);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
        await fotografar(tester, 'novo_lancamento_pendencias_$sufixo');
      });

      testWidgets('pendencias_confirmar_$sufixo', (final tester) async {
        await prepararDemo(tester);
        final router = await abrirApp(tester, brilho, escala);
        router.go(Rotas.pendencias);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Confirmar').first);
        await fotografar(tester, 'pendencias_confirmar_$sufixo');
      });

      testWidgets('recorrencias_encerradas_$sufixo', (final tester) async {
        await prepararDemo(tester);
        await tester.runAsync(() async {
          final ana = conta.sessao.usuarioId;
          final recorrencias = criarRecorrencias(db, conta.sessao);
          await recorrencias.cadastrar(
            tipo: TipoLancamento.receita,
            categoriaId: (await categoria(
              db,
              ana,
              'Salário',
              TipoLancamento.receita,
            )).id,
            descricao: 'Salário',
            valor: Decimal.parse('5000'),
            periodicidade: Periodicidade.mensal,
            dataInicio: DateTime(2026, 11, 5),
          );
          final academia = await recorrencias.cadastrar(
            tipo: TipoLancamento.despesa,
            categoriaId: (await categoria(
              db,
              ana,
              'Saúde',
              TipoLancamento.despesa,
            )).id,
            descricao: 'Academia',
            valor: Decimal.parse('120'),
            periodicidade: Periodicidade.mensal,
            dataInicio: DateTime(2026, 6, 10),
          );
          await recorrencias.encerrar(academia);
        });
        final router = await abrirApp(tester, brilho, escala);
        router.go(Rotas.recorrencias);
        await tester.pumpAndSettle();
        expect(find.text('Encerradas'), findsOneWidget);
        await fotografar(tester, 'recorrencias_encerradas_$sufixo');
      });
    }
  }
}
