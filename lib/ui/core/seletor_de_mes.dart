import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';

class SeletorDeMes extends StatelessWidget {
  const SeletorDeMes({
    required this.competencia,
    required this.aoAnterior,
    required this.aoProximo,
    super.key,
  });

  final DateTime competencia;
  final VoidCallback aoAnterior;
  final VoidCallback aoProximo;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tema.colorScheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Espacos.minimo),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Mês anterior',
              onPressed: aoAnterior,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  formatarMes(competencia),
                  textAlign: TextAlign.center,
                  style: context.tipografia.tituloDeSecao,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Próximo mês',
              onPressed: aoProximo,
            ),
          ],
        ),
      ),
    );
  }
}
