import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MaisView extends StatelessWidget {
  const MaisView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<MaisViewModel>(
        create: (_) => getIt<MaisViewModel>(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MaisViewModel>();
    ouvirResultado(context, vm.sair);
    return TelaBase(
      titulo: 'Mais',
      child: ListView(
        children: [
          for (final (icone, titulo, rota) in const [
            (Icons.category_outlined, 'Categorias', Rotas.categorias),
            (Icons.repeat, 'Recorrências', Rotas.recorrencias),
            (Icons.pending_actions_outlined, 'Pendências', Rotas.pendencias),
            (Icons.insights_outlined, 'Análise de gastos', Rotas.analise),
          ])
            ListTile(
              leading: Icon(icone),
              title: Text(titulo),
              onTap: () => context.push<void>(rota),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            enabled: !vm.sair.running,
            onTap: () => _sair(context, vm),
          ),
        ],
      ),
    );
  }

  Future<void> _sair(final BuildContext context, final MaisViewModel vm) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Sair da conta?',
      mensagem: 'Para voltar, entre de novo com e-mail e senha.',
      rotuloConfirmar: 'Sair',
    );
    if (confirmou) await vm.sair.execute();
  }
}
