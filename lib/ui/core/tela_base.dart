import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class TelaBase extends StatelessWidget {
  const TelaBase({
    required this.titulo,
    required this.child,
    this.rodape,
    this.acoes = const [],
    super.key,
  });

  final String titulo;
  final Widget child;
  final Widget? rodape;
  final List<Widget> acoes;

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(titulo), actions: acoes),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: child),
          if (rodape case final rodape?)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Espacos.medio,
                  Espacos.intermediario,
                  Espacos.medio,
                  Espacos.medio,
                ),
                child: rodape,
              ),
            ),
        ],
      ),
    ),
  );
}
