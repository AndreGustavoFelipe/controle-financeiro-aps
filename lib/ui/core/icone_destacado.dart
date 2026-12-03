import 'package:controle_financeiro/ui/helper/raios.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class IconeDestacado extends StatelessWidget {
  const IconeDestacado({
    required this.icone,
    this.tom = Tom.neutro,
    this.tamanho = 40,
    super.key,
  });

  final IconData icone;
  final Tom tom;
  final double tamanho;

  @override
  Widget build(final BuildContext context) {
    final (:frente, :fundo) = context.tom(tom);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: tamanho,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.circular(Raios.medio),
          ),
          child: Center(
            child: Icon(icone, color: frente, size: tamanho * 0.55),
          ),
        ),
      ),
    );
  }
}
