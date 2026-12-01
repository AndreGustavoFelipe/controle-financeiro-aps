/// A falha que já traz a frase para a tela (a recusa de uma regra no service).
abstract interface class FalhaComMensagem implements Exception {
  String get mensagemAmigavel;
}

/// Traduz qualquer erro para a frase da tela: nunca o tipo nem o stack.
String mensagemDeErro(final Object erro) {
  if (erro is FalhaComMensagem) return erro.mensagemAmigavel;
  final texto = erro.toString();
  if (texto.startsWith('Exception: ')) {
    return texto.substring('Exception: '.length);
  }
  return 'Não foi possível concluir. Tente novamente.';
}
