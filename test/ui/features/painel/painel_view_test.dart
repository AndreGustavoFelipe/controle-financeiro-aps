import 'dart:async';

import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/main.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';
import '../../../apoio/telas.dart';

class _AnaliseQueEspera extends AnaliseService {
  _AnaliseQueEspera(final AppDatabase db, final SessaoService sessao)
    : super(
        lancamentos: db.lancamentoDao,
        categorias: db.categoriaDao,
        alertas: db.alertaDao,
        sessao: sessao,
        agora: () => agoraFixo,
      );

  Completer<void>? espera;

  @override
  Future<Painel> painel(final DateTime competencia) async {
    await espera?.future;
    return super.painel(competencia);
  }
}

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    registrarTelas(db, conta);
  });
  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

  Future<void> entrar(final WidgetTester tester) async {
    await tester.runAsync(() => cadastrarUsuario(conta, 'ana@exemplo.com'));
  }

  Future<void> abrirPainel(final WidgetTester tester) async {
    await tester.pumpWidget(App(router: criarRouter(sessao: conta.sessao)));
    await tester.pumpAndSettle();
  }

  Future<void> lancarComAlerta(final WidgetTester tester) async {
    await tester.runAsync(() async {
      final ana = conta.sessao.usuarioId;
      final alimentacao = await categoria(
        db,
        ana,
        'Alimentação',
        TipoLancamento.despesa,
      );
      final orcamento = criarOrcamento(db, conta.sessao);
      await orcamento.definirLimites(DateTime(2026, 12), {
        alimentacao.id: Decimal.parse('50'),
      });
      await criarLancamentos(db, conta.sessao, orcamento: orcamento).registrar(
        tipo: TipoLancamento.despesa,
        categoriaId: alimentacao.id,
        valor: Decimal.parse('42.5'),
        data: DateTime(2026, 12, 1),
      );
    });
  }

  testWidgets('mês sem lançamentos mostra o saldo e o vazio', (
    final tester,
  ) async {
    await entrar(tester);
    await abrirPainel(tester);

    expect(find.text('Saldo atual'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('Sem lançamentos neste mês'), findsOneWidget);
    expect(find.text('Despesas por categoria'), findsNothing);
    expect(
      find.widgetWithText(FilledButton, 'Novo lançamento'),
      findsOneWidget,
    );
  });

  testWidgets('mês com despesa mostra resumo, alerta e legenda', (
    final tester,
  ) async {
    await entrar(tester);
    await lancarComAlerta(tester);
    await abrirPainel(tester);

    expect(find.text('-R\$ 42,50'), findsOneWidget);
    expect(find.text('Receitas'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('Despesas'), findsOneWidget);
    expect(find.text('R\$ 42,50'), findsOneWidget);
    expect(find.text('2 alertas neste mês'), findsOneWidget);
    expect(find.text('Despesas por categoria'), findsOneWidget);
    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('R\$ 42,50 · 100,0%'), findsOneWidget);

    await tester.tap(find.text('2 alertas neste mês'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo atual'), findsNothing);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
  });

  testWidgets('Ver análise abre a Análise por cima das abas', (
    final tester,
  ) async {
    await entrar(tester);
    await lancarComAlerta(tester);
    await abrirPainel(tester);

    await tester.ensureVisible(find.text('Ver análise'));
    await tester.tap(find.text('Ver análise'));
    await tester.pumpAndSettle();

    expect(find.text('Comparação com o mês anterior'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Novo lançamento abre o formulário e volta ao Painel', (
    final tester,
  ) async {
    await entrar(tester);
    await abrirPainel(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Novo lançamento'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Salvar'), findsOneWidget);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Saldo atual'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Novo lançamento'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '42,50');
    await tester.ensureVisible(find.text('Alimentação'));
    await tester.tap(find.text('Alimentação'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Saldo atual'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    expect(find.text('-R\$ 42,50'), findsOneWidget);
    expect(find.text('R\$ 42,50 · 100,0%'), findsOneWidget);
  });

  testWidgets('mês só com receitas mostra o cartão sem despesas', (
    final tester,
  ) async {
    await entrar(tester);
    await tester.runAsync(() async {
      final salario = await categoria(
        db,
        conta.sessao.usuarioId,
        'Salário',
        TipoLancamento.receita,
      );
      await criarLancamentos(db, conta.sessao).registrar(
        tipo: TipoLancamento.receita,
        categoriaId: salario.id,
        valor: Decimal.parse('3000'),
        data: DateTime(2026, 12, 1),
      );
    });
    await abrirPainel(tester);

    expect(find.text('R\$ 3.000,00'), findsNWidgets(2));
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('Sem lançamentos neste mês'), findsNothing);
    expect(find.text('Despesas por categoria'), findsOneWidget);
    expect(find.text('Nenhuma despesa neste mês.'), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('o saldo fica na tela enquanto o mês troca', (
    final tester,
  ) async {
    final analise = _AnaliseQueEspera(db, conta.sessao);
    await getIt.unregister<PainelViewModel>();
    getIt.registerFactory<PainelViewModel>(
      () => PainelViewModel(servico: analise, agora: () => agoraFixo),
    );
    await entrar(tester);
    await lancarComAlerta(tester);
    await abrirPainel(tester);
    expect(find.text('-R\$ 42,50'), findsOneWidget);

    final espera = analise.espera = Completer<void>();
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pump();

    expect(find.text('novembro de 2026'), findsOneWidget);
    expect(find.text('Saldo atual'), findsOneWidget);
    expect(find.text('-R\$ 42,50'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('2 alertas neste mês'), findsNothing);

    espera.complete();
    await tester.pumpAndSettle();
    expect(find.text('-R\$ 42,50'), findsOneWidget);
    expect(find.text('Sem lançamentos neste mês'), findsOneWidget);
  });
}
