import 'dart:math' as math;

import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _luminancia(final Color cor) {
  double canal(final double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * canal(cor.r) + 0.7152 * canal(cor.g) + 0.0722 * canal(cor.b);
}

double _contraste(final Color a, final Color b) {
  final la = _luminancia(a);
  final lb = _luminancia(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (nome, tema) in [
    ('claro', temaClaro()),
    ('escuro', temaEscuro()),
  ]) {
    test(
      'tema $nome: cores da marca com contraste AA sobre as superfícies',
      () {
        final cores = tema.extension<CoresDaMarca>()!;
        final esquema = tema.colorScheme;
        for (final (rotulo, cor) in [
          ('receita', cores.receita),
          ('despesa', cores.despesa),
          ('aviso', cores.aviso),
          ('bloqueio', cores.bloqueio),
          ('progressoOk', cores.progressoOk),
        ]) {
          for (final fundo in [
            esquema.surface,
            esquema.surfaceContainerHighest,
          ]) {
            expect(
              _contraste(cor, fundo),
              greaterThanOrEqualTo(4.5),
              reason: '$rotulo no tema $nome',
            );
          }
        }
      },
    );

    test('tema $nome: traz a tipografia da marca', () {
      expect(tema.extension<TipografiaDaMarca>(), isNotNull);
    });
  }
}
