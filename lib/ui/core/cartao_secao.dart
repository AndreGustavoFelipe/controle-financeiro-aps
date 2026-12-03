import 'package:controle_financeiro/ui/core/cabecalho_de_secao.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class CartaoSecao extends StatelessWidget {
  const CartaoSecao({
    required this.child,
    this.titulo,
    this.acao,
    this.aoTocar,
    this.preenchimento = const EdgeInsets.all(Espacos.medio),
    super.key,
  });

  final Widget child;
  final String? titulo;
  final Widget? acao;
  final VoidCallback? aoTocar;
  final EdgeInsetsGeometry preenchimento;

  @override
  Widget build(final BuildContext context) {
    final titulo = this.titulo;
    final conteudo = Padding(
      padding: preenchimento,
      child: titulo == null
          ? child
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CabecalhoDeSecao(titulo: titulo, acao: acao),
                const SizedBox(height: Espacos.intermediario),
                child,
              ],
            ),
    );
    final aoTocar = this.aoTocar;
    return Card(
      child: aoTocar == null
          ? conteudo
          : InkWell(onTap: aoTocar, child: conteudo),
    );
  }
}
