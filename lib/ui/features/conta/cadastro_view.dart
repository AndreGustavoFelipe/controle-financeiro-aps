import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

const _textoDoTermo =
    'Os dados que você registra neste aplicativo ficam guardados só neste '
    'aparelho e são usados só para o seu controle financeiro. Nada é enviado '
    'a servidores nem a outras pessoas.\n\n'
    'Ao apagar o aplicativo, os dados são apagados junto.\n\n'
    'A data e a hora do seu aceite ficam registradas.';

class CadastroView extends StatelessWidget {
  const CadastroView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<CadastroViewModel>(
        create: (_) => getIt<CadastroViewModel>(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<CadastroViewModel>();
    ouvirResultado(
      context,
      vm.cadastrar,
      aoOk: (final cadastrou) {
        if (cadastrou) context.go(Rotas.inicial);
      },
    );
    return TelaBase(
      titulo: 'Criar conta',
      rodape: BotaoAcao(
        rotulo: 'Criar conta',
        ocupado: vm.cadastrar.running,
        bloqueio: vm.bloqueioDe(AcaoCadastro.cadastrar),
        aoBloqueado: () => vm.tentar(AcaoCadastro.cadastrar),
        onPressed: vm.cadastrar.execute,
      ),
      child: ListView(
        padding: const EdgeInsets.all(Espacos.medio),
        children: [
          CampoRotulado(
            rotulo: 'Nome',
            pendencia: vm.pendenciaDe(CampoCadastro.nome),
            child: TextField(
              onChanged: vm.alterarNome,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
            ),
          ),
          CampoRotulado(
            rotulo: 'E-mail',
            pendencia: vm.pendenciaDe(CampoCadastro.email),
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
            pendencia: vm.pendenciaDe(CampoCadastro.senha),
            child: TextField(
              onChanged: vm.alterarSenha,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.newPassword],
            ),
          ),
          CampoRotulado(
            rotulo: 'Termo de consentimento',
            pendencia: vm.pendenciaDe(CampoCadastro.termo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  value: vm.aceitouTermo,
                  onChanged: (final marcado) =>
                      vm.alterarAceite(marcado ?? false),
                  title: const Text('Li e aceito o termo de consentimento'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                TextButton(
                  onPressed: () => _mostrarTermo(context),
                  child: const Text('Ler o termo'),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.go(Rotas.entrar),
            child: const Text('Já tenho conta'),
          ),
        ],
      ),
    );
  }
}

Future<void> _mostrarTermo(final BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (final contexto) {
        final textos = Theme.of(contexto).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Espacos.grande,
              0,
              Espacos.grande,
              Espacos.grande,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Termo de consentimento', style: textos.titleLarge),
                const SizedBox(height: Espacos.medio),
                Text(_textoDoTermo, style: textos.bodyLarge),
                const SizedBox(height: Espacos.grande),
                FilledButton(
                  onPressed: () => Navigator.of(contexto).pop(),
                  child: const Text('Fechar'),
                ),
              ],
            ),
          ),
        );
      },
    );
