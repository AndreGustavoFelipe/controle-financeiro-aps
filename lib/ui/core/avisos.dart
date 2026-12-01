import 'package:material_ui/material_ui.dart';

void mostrarErro(final BuildContext context, final String mensagem) {
  final tema = Theme.of(context);
  final esquema = tema.colorScheme;
  _mostrar(
    context,
    SnackBar(
      content: Text(
        mensagem,
        style: tema.textTheme.bodyMedium?.copyWith(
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
    _mostrar(context, SnackBar(content: Text(mensagem)));

void _mostrar(final BuildContext context, final SnackBar aviso) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(aviso);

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
