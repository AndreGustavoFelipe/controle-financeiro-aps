import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AbasView extends StatelessWidget {
  const AbasView({required this.navegacao, super.key});

  final StatefulNavigationShell navegacao;

  @override
  Widget build(final BuildContext context) => Scaffold(
    body: navegacao,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navegacao.currentIndex,
      onDestinationSelected: (final aba) => navegacao.goBranch(
        aba,
        initialLocation: aba == navegacao.currentIndex,
      ),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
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
          icon: Icon(Icons.flag_outlined),
          selectedIcon: Icon(Icons.flag),
          label: 'Metas',
        ),
        NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Mais'),
      ],
    ),
  );
}
