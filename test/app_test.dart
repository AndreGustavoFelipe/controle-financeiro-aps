import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/main.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio/conta.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    getIt
      ..registerFactory<CadastroViewModel>(
        () => CadastroViewModel(servico: conta.conta),
      )
      ..registerFactory<EntrarViewModel>(
        () => EntrarViewModel(servico: conta.conta),
      )
      ..registerFactory<MaisViewModel>(
        () => MaisViewModel(servico: conta.conta),
      );
  });
  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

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

  testWidgets('cria a conta, sai e volta para Entrar', (final tester) async {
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

    expect(conta.sessao.autenticado, isTrue);
    expect(find.text('Mais'), findsOneWidget);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Sair'));
    await tester.pumpAndSettle();

    expect(conta.sessao.autenticado, isFalse);
    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
  });
}
