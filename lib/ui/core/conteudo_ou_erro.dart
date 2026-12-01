import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class ConteudoOuErro extends StatelessWidget {
  const ConteudoOuErro({
    required this.pronto,
    required this.erro,
    required this.aoTentarDeNovo,
    required this.child,
    super.key,
  });

  final bool pronto;
  final String? erro;
  final VoidCallback aoTentarDeNovo;
  final Widget child;

  @override
  Widget build(final BuildContext context) {
    if (erro case final erro?) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacos.grande),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                erro,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: Espacos.medio),
              OutlinedButton(
                onPressed: aoTentarDeNovo,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }
    if (!pronto) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Carregando'),
      );
    }
    return child;
  }
}
