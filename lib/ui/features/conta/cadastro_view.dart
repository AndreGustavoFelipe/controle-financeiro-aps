import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/campo_de_senha.dart';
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacos.medio),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      decoration: const InputDecoration(
                        hintText: 'nome@exemplo.com',
                      ),
                    ),
                  ),
                  CampoRotulado(
                    rotulo: 'Senha',
                    pendencia: vm.pendenciaDe(CampoCadastro.senha),
                    child: CampoDeSenha(
                      aoMudar: vm.alterarSenha,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                ],
              ),
            ),
            CampoRotulado(
              rotulo: 'Termo de consentimento',
              pendencia: vm.pendenciaDe(CampoCadastro.termo),
              child: _CartaoDoTermo(vm: vm),
            ),
            Center(
              child: TextButton(
                onPressed: () => context.go(Rotas.entrar),
                child: const Text('Já tenho conta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoDoTermo extends StatelessWidget {
  const _CartaoDoTermo({required this.vm});

  final CadastroViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final secundaria = Theme.of(context).colorScheme.onSurfaceVariant;
    return CartaoSecao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconeDestacado(
                icone: Icons.privacy_tip_outlined,
                tom: Tom.marca,
              ),
              const SizedBox(width: Espacos.intermediario),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Seus dados ficam só neste aparelho.',
                      style: textos.titleSmall,
                    ),
                    Text(
                      'Nada é enviado a servidores nem a outras pessoas.',
                      style: textos.bodyMedium?.copyWith(color: secundaria),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacos.pequeno),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => _lerOTermo(context, vm),
              child: const Text('Ler o termo'),
            ),
          ),
          CheckboxListTile(
            value: vm.aceitouTermo,
            onChanged: (final marcado) => vm.alterarAceite(marcado ?? false),
            title: const Text('Li e aceito o termo de consentimento'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

Future<void> _lerOTermo(
  final BuildContext context,
  final CadastroViewModel vm,
) async {
  final aceitou = await showModalBottomSheet<bool>(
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
              BotaoAcao(
                rotulo: 'Aceitar o termo',
                onPressed: () => Navigator.of(contexto).pop(true),
              ),
              const SizedBox(height: Espacos.pequeno),
              OutlinedButton(
                onPressed: () => Navigator.of(contexto).pop(),
                child: const Text('Fechar'),
              ),
            ],
          ),
        ),
      );
    },
  );
  if ((aceitou ?? false) && context.mounted) vm.alterarAceite(true);
}
