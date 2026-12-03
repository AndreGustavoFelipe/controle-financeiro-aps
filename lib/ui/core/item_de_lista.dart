import 'package:controle_financeiro/ui/core/icone_destacado.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class ItemDeLista extends StatelessWidget {
  const ItemDeLista({
    required this.titulo,
    this.subtitulo,
    this.icone,
    this.tom = Tom.neutro,
    this.fim,
    this.aoTocar,
    super.key,
  });

  final String titulo;
  final String? subtitulo;
  final IconData? icone;
  final Tom tom;
  final Widget? fim;
  final VoidCallback? aoTocar;

  @override
  Widget build(final BuildContext context) {
    final icone = this.icone;
    final subtitulo = this.subtitulo;
    return ListTile(
      leading: icone == null ? null : IconeDestacado(icone: icone, tom: tom),
      title: Text(titulo),
      subtitle: subtitulo == null ? null : Text(subtitulo),
      trailing: fim,
      onTap: aoTocar,
    );
  }
}
