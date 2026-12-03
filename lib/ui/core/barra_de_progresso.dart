import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

class BarraDeProgresso extends StatelessWidget {
  const BarraDeProgresso({
    required this.percentual,
    required this.cor,
    required this.rotulo,
    super.key,
  });

  final Decimal? percentual;
  final Color cor;
  final String rotulo;

  static const double _altura = 10;

  @override
  Widget build(final BuildContext context) => LinearProgressIndicator(
    value: _fracao(percentual),
    color: cor,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    minHeight: _altura,
    borderRadius: BorderRadius.circular(_altura / 2),
    semanticsLabel: rotulo,
  );

  // O double só existe aqui, para desenhar; acima de 100% a barra fica cheia.
  static double _fracao(final Decimal? percentual) =>
      percentual == null ? 0 : (percentual.toDouble() / 100).clamp(0.0, 1.0);
}
