import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

extension AparenciaDoTipo on TipoLancamento {
  IconData get icone => switch (this) {
    TipoLancamento.receita => Icons.south_west,
    TipoLancamento.despesa => Icons.north_east,
  };

  Tom get tom => switch (this) {
    TipoLancamento.receita => Tom.receita,
    TipoLancamento.despesa => Tom.despesa,
  };
}

class SeletorDeTipo extends StatelessWidget {
  const SeletorDeTipo({
    required this.tipo,
    required this.aoMudar,
    this.plural = false,
    super.key,
  });

  final TipoLancamento tipo;
  final ValueChanged<TipoLancamento> aoMudar;
  final bool plural;

  @override
  Widget build(final BuildContext context) => SegmentedButton<TipoLancamento>(
    segments: [
      for (final opcao in [TipoLancamento.despesa, TipoLancamento.receita])
        ButtonSegment(
          value: opcao,
          icon: Icon(opcao.icone),
          label: Text(plural ? opcao.rotuloPlural : opcao.rotulo),
        ),
    ],
    selected: {tipo},
    onSelectionChanged: (final escolhidos) => aoMudar(escolhidos.first),
    showSelectedIcon: false,
    expandedInsets: EdgeInsets.zero,
  );
}
