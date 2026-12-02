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
  Widget build(final BuildContext context) => Row(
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
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right),
        tooltip: 'Próximo mês',
        onPressed: aoProximo,
      ),
    ],
  );
}
