import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class ItemDaLegenda extends StatelessWidget {
  const ItemDaLegenda({
    required this.cor,
    required this.rotulo,
    this.fim,
    super.key,
  });

  final Color cor;
  final String rotulo;
  final Widget? fim;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ponto = ExcludeSemantics(
      child: SizedBox.square(
        dimension: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
      ),
    );
    final fim = this.fim;
    if (fim == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ponto,
          const SizedBox(width: Espacos.pequeno),
          Text(rotulo, style: textos.bodySmall),
        ],
      );
    }
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Espacos.minimo),
        child: Row(
          children: [
            ponto,
            const SizedBox(width: Espacos.pequeno),
            Expanded(child: Text(rotulo, style: textos.bodyMedium)),
            const SizedBox(width: Espacos.pequeno),
            fim,
          ],
        ),
      ),
    );
  }
}
