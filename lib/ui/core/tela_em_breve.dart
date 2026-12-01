import 'package:controle_financeiro/ui/core/tela_base.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class TelaEmBreve extends StatelessWidget {
  const TelaEmBreve(this.titulo, {super.key});

  final String titulo;

  @override
  Widget build(final BuildContext context) => TelaBase(
    titulo: titulo,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(Espacos.grande),
        child: Text(
          'Será implementada em breve.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ),
  );
}
