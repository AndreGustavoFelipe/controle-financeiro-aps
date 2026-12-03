import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/main.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';
import '../../../apoio/telas.dart';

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

  Future<void> abrirAnalise(final WidgetTester tester) async {
    final router = criarRouter(sessao: conta.sessao);
    await tester.pumpWidget(App(router: router));
    await tester.pumpAndSettle();
    router.go(Rotas.analise);
    await tester.pumpAndSettle();
  }

  testWidgets('sem lançamentos mostra os dois vazios', (final tester) async {
    await tester.runAsync(() => cadastrarUsuario(conta, 'ana@exemplo.com'));
    await abrirAnalise(tester);

    expect(find.text('Sem despesas neste mês nem no anterior'), findsOneWidget);
    expect(find.text('Sem lançamentos nestes 6 meses'), findsOneWidget);
  });

  testWidgets('mostra o que subiu, o que desceu e o que não tem base', (
    final tester,
  ) async {
    await tester.runAsync(() async {
      final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
      final lancamentos = criarLancamentos(db, conta.sessao);
      Future<void> despesa(
        final String nome,
        final String valor,
        final DateTime data,
      ) async => lancamentos.registrar(
        tipo: TipoLancamento.despesa,
        categoriaId: (await categoria(
          db,
          ana,
          nome,
          TipoLancamento.despesa,
        )).id,
        valor: Decimal.parse(valor),
        data: data,
      );
      await despesa('Alimentação', '100', DateTime(2026, 11, 5));
      await despesa('Alimentação', '150', DateTime(2026, 12, 1));
      await despesa('Transporte', '200', DateTime(2026, 11, 5));
      await despesa('Transporte', '100', DateTime(2026, 12, 1));
      await despesa('Lazer', '30', DateTime(2026, 12, 1));
    });
    await abrirAnalise(tester);

    expect(find.text('Comparação com o mês anterior'), findsOneWidget);
    expect(find.text('+50,0%'), findsOneWidget);
    expect(find.text('-50,0%'), findsOneWidget);
    expect(find.text('Sem base de comparação'), findsOneWidget);
    expect(find.text('Este mês: R\$ 150,00'), findsOneWidget);
    expect(find.text('Mês anterior: R\$ 200,00'), findsOneWidget);
    expect(find.text('Despesas R\$ 280,00'), findsOneWidget);
    expect(find.text('Despesas R\$ 300,00'), findsOneWidget);
    expect(find.text('Receitas R\$ 0,00'), findsNWidgets(6));
    expect(find.text('dezembro de 2026'), findsNWidgets(2));
    expect(find.text('julho de 2026'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('dezembro de 2026').last).dy,
      lessThan(tester.getTopLeft(find.text('novembro de 2026')).dy),
    );
    expect(find.byType(NavigationBar), findsNothing);
  });
}
