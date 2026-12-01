import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class TelaBase extends StatelessWidget {
  const TelaBase({
    required this.titulo,
    required this.child,
    this.rodape,
    super.key,
  });

  final String titulo;
  final Widget child;
  final Widget? rodape;

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(titulo)),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          if (rodape case final rodape?)
            Padding(
              padding: const EdgeInsets.all(Espacos.medio),
              child: rodape,
            ),
        ],
      ),
    ),
  );
}
