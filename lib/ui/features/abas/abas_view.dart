import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AbasView extends StatelessWidget {
  const AbasView({required this.navegacao, super.key});

  final StatefulNavigationShell navegacao;

  @override
  Widget build(final BuildContext context) => Scaffold(
    body: navegacao,
    bottomNavigationBar: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      // Em 1,3x "Lançamentos" quebraria no meio da palavra; o ícone continua
      // dizendo qual é a aba.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: NavigationBar(
          selectedIndex: navegacao.currentIndex,
          onDestinationSelected: (final aba) => navegacao.goBranch(
            aba,
            initialLocation: aba == navegacao.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Painel',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Lançamentos',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Orçamento',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings),
              label: 'Metas',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz),
              label: 'Mais',
            ),
          ],
        ),
      ),
    ),
  );
}
