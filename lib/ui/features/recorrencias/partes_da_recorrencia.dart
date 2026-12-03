import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:material_ui/material_ui.dart';

class CartaoComAcoes extends StatelessWidget {
  const CartaoComAcoes({
    required this.item,
    required this.acoes,
    this.detalhe,
    super.key,
  });

  final Widget item;
  final Widget? detalhe;
  final List<Widget> acoes;

  @override
  Widget build(final BuildContext context) {
    final detalhe = this.detalhe;
    return CartaoSecao(
      preenchimento: const EdgeInsets.symmetric(vertical: Espacos.pequeno),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          item,
          if (detalhe != null)
            // Alinhado ao texto do item (ícone de 40 entre as margens do
            // ListTile), mas com a largura toda: ao lado do valor, a data
            // quebrava no meio em 1,3×.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Espacos.medio + 40 + Espacos.medio,
                0,
                Espacos.medio,
                Espacos.minimo,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: detalhe,
              ),
            ),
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
}
