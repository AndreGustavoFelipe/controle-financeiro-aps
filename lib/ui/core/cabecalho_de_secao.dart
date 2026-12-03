import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class CabecalhoDeSecao extends StatelessWidget {
  const CabecalhoDeSecao({required this.titulo, this.acao, super.key});

  final String titulo;
  final Widget? acao;

  @override
  Widget build(final BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(titulo, style: context.tipografia.tituloDeSecao),
        ),
      ),
      ?acao,
    ],
  );
}
