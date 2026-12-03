import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

extension RotuloDaCategoria on Categoria {
  String get rotulo => ativa ? nome : '$nome (desativada)';
}

class ChipsDeCategoria extends StatelessWidget {
  const ChipsDeCategoria({
    required this.categorias,
    required this.escolhida,
    required this.aoEscolher,
    super.key,
  });

  final Iterable<Categoria> categorias;
  final int? escolhida;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(final BuildContext context) => Wrap(
    spacing: Espacos.pequeno,
    runSpacing: Espacos.pequeno,
    children: [
      for (final categoria in categorias)
        ChoiceChip(
          label: Text(categoria.rotulo),
          selected: categoria.id == escolhida,
          onSelected: (_) => aoEscolher(categoria.id),
        ),
    ],
  );
}
