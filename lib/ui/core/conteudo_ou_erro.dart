import 'package:controle_financeiro/ui/core/estado_vazio.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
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
      return EstadoVazio(
        icone: Icons.error_outline,
        tom: Tom.bloqueio,
        titulo: erro,
        rotuloDaAcao: 'Tentar de novo',
        aoAgir: aoTentarDeNovo,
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
