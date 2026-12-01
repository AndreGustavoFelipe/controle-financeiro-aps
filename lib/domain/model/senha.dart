import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const _iteracoes = 10000;
const _separador = r'$';

String gerarSalAleatorio() {
  final aleatorio = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      aleatorio.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

/// Devolve o texto a guardar: "sal$hash", os dois em hex.
String gerarHashDeSenha(final String senha, final String sal) {
  var resumo = sha256.convert(utf8.encode('$sal$senha'));
  for (var i = 1; i < _iteracoes; i++) {
    resumo = sha256.convert(resumo.bytes);
  }
  return '$sal$_separador$resumo';
}

bool senhaConfere(final String senha, final String guardado) {
  final corte = guardado.indexOf(_separador);
  if (corte <= 0) return false;
  return gerarHashDeSenha(senha, guardado.substring(0, corte)) == guardado;
}
