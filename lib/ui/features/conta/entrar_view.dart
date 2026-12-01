import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class EntrarView extends StatelessWidget {
  const EntrarView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<EntrarViewModel>(
        create: (_) => getIt<EntrarViewModel>(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<EntrarViewModel>();
    ouvirResultado(
      context,
      vm.entrar,
      aoOk: (final entrou) {
        if (entrou) context.go(Rotas.inicial);
      },
    );
    return TelaBase(
      titulo: 'Entrar',
      rodape: BotaoAcao(
        rotulo: 'Entrar',
        ocupado: vm.entrar.running,
        bloqueio: vm.bloqueioDe(AcaoEntrar.entrar),
        aoBloqueado: () => vm.tentar(AcaoEntrar.entrar),
        onPressed: vm.entrar.execute,
      ),
      child: ListView(
        padding: const EdgeInsets.all(Espacos.medio),
        children: [
          CampoRotulado(
            rotulo: 'E-mail',
            pendencia: vm.pendenciaDe(CampoEntrar.email),
            child: TextField(
              onChanged: vm.alterarEmail,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
          ),
          CampoRotulado(
            rotulo: 'Senha',
            pendencia: vm.pendenciaDe(CampoEntrar.senha),
            child: TextField(
              onChanged: vm.alterarSenha,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
            ),
          ),
          TextButton(
            onPressed: () => context.go(Rotas.cadastro),
            child: const Text('Criar conta'),
          ),
        ],
      ),
    );
  }
}
