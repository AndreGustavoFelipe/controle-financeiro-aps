import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:material_ui/material_ui.dart';

class CartaoComAcoes extends StatelessWidget {
  const CartaoComAcoes({required this.item, required this.acoes, super.key});

  final Widget item;
  final List<Widget> acoes;

  @override
  Widget build(final BuildContext context) => CartaoSecao(
    preenchimento: const EdgeInsets.symmetric(vertical: Espacos.pequeno),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        item,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Espacos.medio),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Espacos.pequeno,
            runSpacing: Espacos.minimo,
            children: acoes,
          ),
        ),
      ],
    ),
  );
}
