import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class Etiqueta extends StatelessWidget {
  const Etiqueta({
    required this.texto,
    this.tom = Tom.neutro,
    this.icone,
    super.key,
  });

  final String texto;
  final Tom tom;
  final IconData? icone;

  @override
  Widget build(final BuildContext context) {
    final (:frente, :fundo) = context.tom(tom);
    final icone = this.icone;
    return DecoratedBox(
      decoration: ShapeDecoration(color: fundo, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espacos.intermediario,
          vertical: Espacos.minimo,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icone != null) ...[
              Icon(icone, size: 16, color: frente),
              const SizedBox(width: Espacos.minimo),
            ],
            Flexible(
              child: Text(
                texto,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: frente,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
