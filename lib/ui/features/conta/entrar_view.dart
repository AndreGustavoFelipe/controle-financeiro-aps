import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/conta/campo_de_senha.dart';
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
    final textos = Theme.of(context).textTheme;
    final secundaria = Theme.of(context).colorScheme.onSurfaceVariant;
    return TelaBase(
      titulo: 'Entrar',
      rodape: BotaoAcao(
        rotulo: 'Entrar',
        ocupado: vm.entrar.running,
        bloqueio: vm.bloqueioDe(AcaoEntrar.entrar),
        aoBloqueado: () => vm.tentar(AcaoEntrar.entrar),
        onPressed: vm.entrar.execute,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacos.medio),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Espacos.grande),
            const Center(
              child: IconeDestacado(
                icone: Icons.account_balance_wallet_outlined,
                tom: Tom.marca,
                tamanho: 72,
              ),
            ),
            const SizedBox(height: Espacos.medio),
            Semantics(
              header: true,
              child: Text(
                'Controle Financeiro',
                style: textos.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: Espacos.pequeno),
            Text(
              'Acompanhe seu saldo, seus gastos e suas metas.',
              style: textos.bodyMedium?.copyWith(color: secundaria),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Espacos.extra),
            AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      decoration: const InputDecoration(
                        hintText: 'nome@exemplo.com',
                      ),
                    ),
                  ),
                  CampoRotulado(
                    rotulo: 'Senha',
                    pendencia: vm.pendenciaDe(CampoEntrar.senha),
                    child: CampoDeSenha(
                      aoMudar: vm.alterarSenha,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      aoEnviar: vm.entrar.execute,
                    ),
                  ),
                ],
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Ainda não tem conta?', style: textos.bodyMedium),
                TextButton(
                  onPressed: () => context.go(Rotas.cadastro),
                  child: const Text('Criar conta'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
