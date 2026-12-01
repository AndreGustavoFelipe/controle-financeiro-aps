import 'package:controle_financeiro/ui/core/avisos.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:material_ui/material_ui.dart';

/// Consome, uma vez, o resultado do comando que terminou. Chame no build.
/// Sem aoErro, o padrão é mostrarErro(mensagemDeErro(erro)).
void ouvirResultado<T>(
  final BuildContext context,
  final Command<T> comando, {
  final void Function(T valor)? aoOk,
  final void Function(Exception erro)? aoErro,
}) {
  final resultado = comando.result;
  if (resultado == null || (resultado is Ok<T> && aoOk == null)) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!identical(comando.result, resultado) || !context.mounted) return;
    comando.clearResult();
    switch (resultado) {
      case Ok<T>(:final value):
        aoOk!(value);
      case Error<T>(:final error):
        if (aoErro != null) {
          aoErro(error);
        } else {
          mostrarErro(context, mensagemDeErro(error));
        }
    }
  });
}

/// O pop depois de await: só fecha se a rota ainda é a da frente (o segundo
/// toque durante a transição não fecha a tela de baixo).
bool fecharSeAtual<T extends Object?>(final BuildContext context, [final T? resultado]) {
  if (!context.mounted) return false;
  final rota = ModalRoute.of(context);
  if (rota != null && !rota.isCurrent) return false;
  Navigator.of(context).pop(resultado);
  return true;
}
