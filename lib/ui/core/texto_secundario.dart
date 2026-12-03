import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class TextoSecundario extends StatelessWidget {
  const TextoSecundario(this.texto, {this.icone, super.key});

  final String texto;
  final IconData? icone;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme.onSurfaceVariant;
    final frase = Text(
      texto,
      style: tema.textTheme.bodyMedium?.copyWith(color: cor),
    );
    final icone = this.icone;
    if (icone == null) return frase;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: cor),
        const SizedBox(width: Espacos.minimo),
        Flexible(child: frase),
      ],
    );
  }
}
