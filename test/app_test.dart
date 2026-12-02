import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/main.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio/conta.dart';
import 'apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    final orcamento = criarOrcamento(db, conta.sessao);
    final lancamentos = criarLancamentos(
      db,
      conta.sessao,
      orcamento: orcamento,
    );
    final categorias = CategoriaService(
      dao: db.categoriaDao,
      sessao: conta.sessao,
    );
    final recorrencias = criarRecorrencias(
      db,
      conta.sessao,
      orcamento: orcamento,
    );
    final metas = MetaService(dao: db.metaDao, sessao: conta.sessao);
    getIt
      ..registerFactory<CadastroViewModel>(
        () => CadastroViewModel(servico: conta.conta),
      )
      ..registerFactory<EntrarViewModel>(
        () => EntrarViewModel(servico: conta.conta),
      )
      ..registerFactory<MaisViewModel>(
        () => MaisViewModel(servico: conta.conta, recorrencias: recorrencias),
      )
      ..registerFactory<LancamentosViewModel>(
        () => LancamentosViewModel(servico: lancamentos),
      )
      ..registerFactoryParam<LancamentoViewModel, int?, void>(
        (final id, _) => LancamentoViewModel(
          servico: lancamentos,
          id: id,
          agora: () => agoraFixo,
        ),
      )
      ..registerFactory<OrcamentoViewModel>(
        () => OrcamentoViewModel(servico: orcamento, agora: () => agoraFixo),
      )
      ..registerFactory<PainelViewModel>(
        () => PainelViewModel(
          servico: criarAnalise(db, conta.sessao),
          agora: () => agoraFixo,
        ),
      )
      ..registerFactory<AnaliseViewModel>(
        () => AnaliseViewModel(
          servico: criarAnalise(db, conta.sessao),
          agora: () => agoraFixo,
        ),
      )
      ..registerFactoryParam<LimitesViewModel, DateTime?, void>(
        (final competencia, _) => LimitesViewModel(
          servico: orcamento,
          competencia: competencia,
          agora: () => agoraFixo,
        ),
      )
      ..registerFactory<CategoriasViewModel>(
        () => CategoriasViewModel(servico: categorias),
      )
      ..registerFactoryParam<NovaCategoriaViewModel, TipoLancamento?, void>(
        (final tipo, _) =>
            NovaCategoriaViewModel(servico: categorias, tipo: tipo),
      )
      ..registerFactory<RecorrenciasViewModel>(
        () => RecorrenciasViewModel(servico: recorrencias),
      )
      ..registerFactory<NovaRecorrenciaViewModel>(
        () => NovaRecorrenciaViewModel(
          servico: recorrencias,
          agora: () => agoraFixo,
        ),
      )
      ..registerFactory<PendenciasViewModel>(
        () => PendenciasViewModel(servico: recorrencias),
      )
      ..registerFactory<MetasViewModel>(() => MetasViewModel(servico: metas))
      ..registerFactory<NovaMetaViewModel>(
        () => NovaMetaViewModel(servico: metas, agora: () => agoraFixo),
      )
      ..registerFactoryParam<MetaViewModel, int, void>(
        (final id, _) =>
            MetaViewModel(servico: metas, id: id, agora: () => agoraFixo),
      );
  });
  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

  Future<void> cadastrarPelaTela(final WidgetTester tester) async {
    await tester.pumpWidget(App(router: criarRouter(sessao: conta.sessao)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), 'Ana');
    await tester.enterText(campos.at(1), 'ana@exemplo.com');
    await tester.enterText(campos.at(2), 'segredo');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();
  }

  Future<void> abrirAba(final WidgetTester tester, final String aba) async {
    await tester.tap(find.widgetWithText(NavigationDestination, aba));
    await tester.pumpAndSettle();
  }

  for (final brilho in Brightness.values) {
    testWidgets('sem sessão abre em Entrar no tema ${brilho.name}', (
      final tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brilho;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(App(router: criarRouter(sessao: conta.sessao)));
      await tester.pumpAndSettle();

      expect(find.text('Entrar'), findsWidgets);
      expect(find.text('Criar conta'), findsOneWidget);
      final contexto = tester.element(find.byType(Scaffold));
      expect(Theme.of(contexto).brightness, brilho);
    });
  }

  testWidgets('cria a conta, abre no Painel, sai e volta para Entrar', (
    final tester,
  ) async {
    await cadastrarPelaTela(tester);

    expect(conta.sessao.autenticado, isTrue);
    expect(find.text('Saldo atual'), findsOneWidget);
    expect(find.text(r'R$ 0,00'), findsOneWidget);
    expect(find.text('dezembro de 2026'), findsOneWidget);
    expect(find.text('Sem lançamentos neste mês'), findsOneWidget);

    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Sair'));
    await tester.pumpAndSettle();

    expect(conta.sessao.autenticado, isFalse);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });

  testWidgets('registra uma despesa e a vê no histórico e no Painel', (
    final tester,
  ) async {
    await cadastrarPelaTela(tester);

    await abrirAba(tester, 'Lançamentos');
    expect(find.text('Nenhum lançamento'), findsOneWidget);
    await tester.tap(find.text('Novo lançamento'));
    await tester.pumpAndSettle();
    expect(find.text('01/12/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '42,50');
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentação').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Lançamento registrado.'), findsOneWidget);
    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('-R\$ 42,50'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await abrirAba(tester, 'Painel');
    expect(find.text('-R\$ 42,50'), findsOneWidget);
    expect(find.text('Despesas'), findsOneWidget);
    expect(find.text('R\$ 42,50'), findsOneWidget);
    expect(find.text('R\$ 0,00'), findsOneWidget);
    expect(find.text('Despesas por categoria'), findsOneWidget);
    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('R\$ 42,50 · 100,0%'), findsOneWidget);

    await tester.tap(find.text('Ver análise de gastos'));
    await tester.pumpAndSettle();
    expect(find.text('Comparação com o mês anterior'), findsOneWidget);
    expect(find.text('Sem base de comparação'), findsOneWidget);
    expect(find.text('Este mês: R\$ 42,50'), findsOneWidget);
    expect(find.text('Receitas R\$ 0,00'), findsNWidgets(6));
    expect(find.text('Despesas R\$ 42,50'), findsOneWidget);

    await tester.tap(find.byTooltip('Próximo mês'));
    await tester.pumpAndSettle();
    expect(find.text('janeiro de 2027'), findsNWidgets(2));
    expect(find.text('-100,0%'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pumpAndSettle();
    expect(find.text('novembro de 2026'), findsOneWidget);
    expect(find.text('Sem lançamentos neste mês'), findsOneWidget);
    expect(find.text('-R\$ 42,50'), findsOneWidget);
  });

  for (final brilho in Brightness.values) {
    testWidgets('define limites, lança até 80% e vê o alerta no Orçamento, '
        'no tema ${brilho.name}', (final tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brilho;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await cadastrarPelaTela(tester);

      await abrirAba(tester, 'Orçamento');
      expect(find.text('dezembro de 2026'), findsOneWidget);
      expect(find.text('Nenhum limite definido para este mês'), findsOneWidget);

      await tester.tap(find.text('Definir limites'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.widgetWithText(CampoRotulado, 'Alimentação'),
          matching: find.byType(TextField),
        ),
        '100',
      );
      await tester.pump();
      expect(find.text(r'R$ 100,00'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await tester.pumpAndSettle();

      expect(find.text('Limites salvos.'), findsOneWidget);
      expect(find.text(r'R$ 0,00 de R$ 100,00'), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await abrirAba(tester, 'Lançamentos');
      await tester.tap(find.text('Novo lançamento'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '80');
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alimentação').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Lançamento registrado. Alimentação atingiu 80% do limite. '
          'O total do mês atingiu 80% do limite.',
        ),
        findsOneWidget,
      );

      await abrirAba(tester, 'Orçamento');
      expect(find.text(r'R$ 80,00 de R$ 100,00'), findsNWidgets(2));
      expect(find.text('Alertas do mês'), findsOneWidget);
      expect(find.text('Alimentação atingiu 80% do limite'), findsOneWidget);
      expect(find.text('O total do mês atingiu 80% do limite'), findsOneWidget);

      await abrirAba(tester, 'Painel');
      await tester.tap(find.text('2 alertas neste mês'));
      await tester.pumpAndSettle();
      expect(find.text('Alertas do mês'), findsOneWidget);

      await tester.tap(find.byTooltip('Mês anterior'));
      await tester.pumpAndSettle();
      expect(find.text('novembro de 2026'), findsOneWidget);
      expect(find.text('Nenhum limite definido para este mês'), findsOneWidget);
    });
  }

  testWidgets('filtra o histórico, edita e exclui um lançamento', (
    final tester,
  ) async {
    await cadastrarPelaTela(tester);
    await tester.runAsync(() async {
      final servico = criarLancamentos(db, conta.sessao);
      final ana = conta.sessao.usuarioId;
      for (final (nome, valor) in [
        ('Alimentação', '10'),
        ('Transporte', '20'),
      ]) {
        await servico.registrar(
          tipo: TipoLancamento.despesa,
          categoriaId: (await categoria(
            db,
            ana,
            nome,
            TipoLancamento.despesa,
          )).id,
          valor: Decimal.parse(valor),
          data: DateTime(2026, 11, 5),
        );
      }
    });

    await abrirAba(tester, 'Lançamentos');
    expect(find.text(r'-R$ 10,00'), findsOneWidget);
    expect(find.text(r'-R$ 20,00'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentação').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text(r'-R$ 20,00'), findsNothing);
    expect(find.text(r'-R$ 10,00'), findsOneWidget);

    await tester.tap(find.text(r'-R$ 10,00'));
    await tester.pumpAndSettle();
    expect(find.text('Editar lançamento'), findsOneWidget);
    expect(find.text('05/11/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '25');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Lançamento atualizado.'), findsOneWidget);
    expect(find.text(r'-R$ 25,00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text(r'-R$ 25,00'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir este lançamento?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Lançamento excluído.'), findsOneWidget);
    expect(find.text('Nenhum lançamento neste filtro'), findsOneWidget);
  });

  testWidgets('cria e desativa categoria pelo Mais', (final tester) async {
    await cadastrarPelaTela(tester);
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categorias'));
    await tester.pumpAndSettle();

    expect(find.text('Alimentação'), findsOneWidget);
    await tester.tap(find.text('Receitas'));
    await tester.pumpAndSettle();
    expect(find.text('Salário'), findsOneWidget);

    await tester.tap(find.text('Nova categoria'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'salário');
    await tester.pump();
    expect(find.text('Já existe com esse nome'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Aluguel recebido');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Categoria criada.'), findsOneWidget);
    expect(find.text('Aluguel recebido'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Desativar').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Desativar a categoria Aluguel recebido?'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Desativar').last);
    await tester.pumpAndSettle();

    expect(find.text('Desativada'), findsOneWidget);
  });

  testWidgets('cria meta, aporta até passar de 100% e volta à lista', (
    final tester,
  ) async {
    await cadastrarPelaTela(tester);

    await abrirAba(tester, 'Metas');
    expect(find.text('Nenhuma meta ainda'), findsOneWidget);
    await tester.tap(find.text('Nova meta'));
    await tester.pumpAndSettle();
    expect(find.text('Sem prazo'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o título'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Reformar a cozinha');
    await tester.enterText(find.byType(TextField).at(1), '100');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Meta criada.'), findsOneWidget);
    expect(find.text('R\$ 0,00 de R\$ 100,00'), findsOneWidget);
    expect(find.text('0,0%'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reformar a cozinha'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum aporte ainda'), findsOneWidget);
    await tester.tap(find.text('Registrar aporte'));
    await tester.pumpAndSettle();
    expect(find.text('01/12/2026'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '120');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Registrar'));
    await tester.pumpAndSettle();

    expect(find.text('Aporte registrado.'), findsOneWidget);
    expect(find.text('120,0%'), findsOneWidget);
    expect(find.text('Meta atingida'), findsOneWidget);
    expect(await db.select(db.lancamentos).get(), isEmpty);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('120,0%'), findsOneWidget);
    expect(find.text('R\$ 120,00 de R\$ 100,00'), findsOneWidget);
  });

  testWidgets('a análise abre pelo Mais', (final tester) async {
    await cadastrarPelaTela(tester);

    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Análise de gastos'));
    await tester.pumpAndSettle();
    expect(find.text('Sem despesas neste mês nem no anterior'), findsOneWidget);
    expect(find.text('Sem lançamentos nestes 6 meses'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('cadastra recorrência, confirma a pendência ajustando o valor '
      'e encerra', (final tester) async {
    await cadastrarPelaTela(tester);
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recorrências'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma recorrência cadastrada'), findsOneWidget);

    await tester.tap(find.text('Nova recorrência'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe a descrição'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Moradia').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Aluguel');
    await tester.enterText(find.byType(TextField).at(1), '1.200');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Recorrência cadastrada.'), findsOneWidget);
    expect(find.text('Aluguel'), findsOneWidget);
    expect(find.text('Encerrar'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Pendências'));
    await tester.pumpAndSettle();
    expect(find.text('01/12/2026 · Moradia'), findsOneWidget);
    await tester.tap(find.text('Aluguel'));
    await tester.pumpAndSettle();
    expect(find.text('1.200,00'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1.250,90');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('Ocorrência confirmada.'), findsOneWidget);
    expect(find.text('Não há ocorrências a confirmar'), findsOneWidget);
    final lancamento = (await db.select(db.lancamentos).get()).single;
    expect(lancamento.valor, Decimal.parse('1250.90'));
    expect(lancamento.descricao, 'Aluguel');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    await tester.tap(find.text('Recorrências'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Encerrar'));
    await tester.pumpAndSettle();
    expect(find.text('Encerrar a recorrência Aluguel?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Encerrar').last);
    await tester.pumpAndSettle();
    expect(find.text('Encerrada'), findsOneWidget);
  });
}
