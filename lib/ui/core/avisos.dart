import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

void mostrarErro(final BuildContext context, final String mensagem) {
  final tema = Theme.of(context);
  final esquema = tema.colorScheme;
  _mostrar(
    context,
    SnackBar(
      content: _Aviso(
        icone: Icons.error_outline,
        corDoIcone: esquema.onErrorContainer,
        mensagem: mensagem,
        estilo: tema.textTheme.bodyMedium?.copyWith(
          color: esquema.onErrorContainer,
        ),
      ),
      backgroundColor: esquema.errorContainer,
      closeIconColor: esquema.onErrorContainer,
      showCloseIcon: true,
    ),
  );
}

void mostrarSucesso(final BuildContext context, final String mensagem) =>
    _mostrar(
      context,
      SnackBar(
        content: _Aviso(
          icone: Icons.check_circle_outline,
          corDoIcone: Theme.of(context).colorScheme.inversePrimary,
          mensagem: mensagem,
        ),
      ),
    );

void _mostrar(final BuildContext context, final SnackBar aviso) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(aviso);

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icone,
    required this.corDoIcone,
    required this.mensagem,
    this.estilo,
  });

  final IconData icone;
  final Color corDoIcone;
  final String mensagem;
  final TextStyle? estilo;

  @override
  Widget build(final BuildContext context) => Row(
    children: [
      Icon(icone, color: corDoIcone),
      const SizedBox(width: Espacos.intermediario),
      Expanded(child: Text(mensagem, style: estilo)),
    ],
  );
}

Future<bool> mostrarConfirmacao(
  final BuildContext context, {
  required final String titulo,
  required final String mensagem,
  final String rotuloConfirmar = 'Confirmar',
}) async {
  final confirmou = await showDialog<bool>(
    context: context,
    builder: (final contexto) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: Text(rotuloConfirmar),
        ),
      ],
    ),
  );
  return confirmou ?? false;
}
