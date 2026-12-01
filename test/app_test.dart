import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final brilho in Brightness.values) {
    testWidgets('abre na tela inicial provisória no tema ${brilho.name}', (
      final tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brilho;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(App(router: criarRouter()));
      await tester.pumpAndSettle();

      expect(find.text('Controle Financeiro'), findsOneWidget);
      expect(find.text('Será implementada em breve.'), findsOneWidget);
      final contexto = tester.element(find.byType(Scaffold));
      expect(Theme.of(contexto).brightness, brilho);
    });
  }
}
