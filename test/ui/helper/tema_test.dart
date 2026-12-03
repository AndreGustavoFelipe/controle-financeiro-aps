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
    final cores = tema.extension<CoresDaMarca>()!;
    final esquema = tema.colorScheme;

    test(
      'tema $nome: cores da marca com contraste AA sobre as superfícies',
      () {
        for (final (rotulo, cor) in [
          ('receita', cores.receita),
          ('despesa', cores.despesa),
          ('aviso', cores.aviso),
          ('bloqueio', cores.bloqueio),
          ('progressoOk', cores.progressoOk),
        ]) {
          for (final (superficie, fundo) in [
            ('surface', esquema.surface),
            ('surfaceContainerLowest', esquema.surfaceContainerLowest),
            ('surfaceContainer', esquema.surfaceContainer),
            ('surfaceContainerHigh', esquema.surfaceContainerHigh),
            ('surfaceContainerHighest', esquema.surfaceContainerHighest),
          ]) {
            expect(
              _contraste(cor, fundo),
              greaterThanOrEqualTo(4.5),
              reason: '$rotulo sobre $superficie no tema $nome',
            );
          }
        }
      },
    );

    test(
      'tema $nome: cada cor da marca com contraste AA sobre o seu fundo',
      () {
        for (final (rotulo, cor, fundo) in [
          ('receita', cores.receita, cores.receitaFundo),
          ('despesa', cores.despesa, cores.despesaFundo),
          ('aviso', cores.aviso, cores.avisoFundo),
          ('bloqueio', cores.bloqueio, cores.bloqueioFundo),
        ]) {
          expect(
            _contraste(cor, fundo),
            greaterThanOrEqualTo(4.5),
            reason: '$rotulo no tema $nome',
          );
        }
      },
    );

    test('tema $nome: paleta do gráfico com 3:1 sobre o fundo do cartão', () {
      final cartao = tema.cardTheme.color!;
      expect(
        cartao,
        nome == 'claro'
            ? esquema.surfaceContainerLowest
            : esquema.surfaceContainer,
      );
      expect(cores.grafico, hasLength(8));
      for (final cor in cores.grafico) {
        expect(
          _contraste(cor, cartao),
          greaterThanOrEqualTo(3),
          reason: '$cor no tema $nome',
        );
      }
    });

    testWidgets('tema $nome: cada tom com contraste AA entre frente e fundo', (
      final tester,
    ) async {
      late BuildContext contexto;
      await tester.pumpWidget(
        MaterialApp(
          theme: tema,
          home: Builder(
            builder: (final c) {
              contexto = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      for (final tom in Tom.values) {
        final (:frente, :fundo) = contexto.tom(tom);
        expect(
          _contraste(frente, fundo),
          greaterThanOrEqualTo(4.5),
          reason: '${tom.name} no tema $nome',
        );
      }
      expect(contexto.paletaDoGrafico, cores.grafico);
    });

    test('tema $nome: traz a tipografia da marca com tamanho', () {
      final tipografia = tema.extension<TipografiaDaMarca>()!;
      expect(tipografia.valorGrande.fontSize, 36);
      expect(tipografia.valorMedio.fontSize, 22);
      expect(tipografia.valor.fontSize, 16);
    });
  }
}
