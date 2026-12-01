import 'package:material_ui/material_ui.dart';

const _semente = Color(0xFF2B5C8F);

ThemeData temaClaro() => _tema(Brightness.light, CoresDaMarca.claro);

ThemeData temaEscuro() => _tema(Brightness.dark, CoresDaMarca.escuro);

ThemeData _tema(final Brightness brilho, final CoresDaMarca cores) {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _semente, brightness: brilho),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
    ),
  );
  return base.copyWith(
    extensions: [cores, TipografiaDaMarca.de(base.textTheme)],
  );
}

extension TemaDaMarca on BuildContext {
  CoresDaMarca get cores => Theme.of(this).extension<CoresDaMarca>()!;
  TipografiaDaMarca get tipografia =>
      Theme.of(this).extension<TipografiaDaMarca>()!;
}

/// Todas com contraste de 4,5:1 ou mais sobre a superfície do tema (WCAG AA).
class CoresDaMarca extends ThemeExtension<CoresDaMarca> {
  const CoresDaMarca({
    required this.receita,
    required this.despesa,
    required this.aviso,
    required this.bloqueio,
    required this.progressoOk,
  });

  static const claro = CoresDaMarca(
    receita: Color(0xFF1E6B34),
    despesa: Color(0xFFB3261E),
    aviso: Color(0xFF8A5100),
    bloqueio: Color(0xFFBA1A1A),
    progressoOk: Color(0xFF1E6B34),
  );

  static const escuro = CoresDaMarca(
    receita: Color(0xFF7DDC8E),
    despesa: Color(0xFFF2B8B5),
    aviso: Color(0xFFFFB95C),
    bloqueio: Color(0xFFFFB4AB),
    progressoOk: Color(0xFF7DDC8E),
  );

  final Color receita;
  final Color despesa;
  final Color aviso;
  final Color bloqueio;
  final Color progressoOk;

  @override
  CoresDaMarca copyWith({
    final Color? receita,
    final Color? despesa,
    final Color? aviso,
    final Color? bloqueio,
    final Color? progressoOk,
  }) => CoresDaMarca(
    receita: receita ?? this.receita,
    despesa: despesa ?? this.despesa,
    aviso: aviso ?? this.aviso,
    bloqueio: bloqueio ?? this.bloqueio,
    progressoOk: progressoOk ?? this.progressoOk,
  );

  @override
  CoresDaMarca lerp(final CoresDaMarca? other, final double t) {
    if (other == null) return this;
    return CoresDaMarca(
      receita: Color.lerp(receita, other.receita, t)!,
      despesa: Color.lerp(despesa, other.despesa, t)!,
      aviso: Color.lerp(aviso, other.aviso, t)!,
      bloqueio: Color.lerp(bloqueio, other.bloqueio, t)!,
      progressoOk: Color.lerp(progressoOk, other.progressoOk, t)!,
    );
  }
}

class TipografiaDaMarca extends ThemeExtension<TipografiaDaMarca> {
  const TipografiaDaMarca({
    required this.valorGrande,
    required this.rotuloCampo,
  });

  factory TipografiaDaMarca.de(final TextTheme texto) => TipografiaDaMarca(
    valorGrande: texto.headlineMedium!.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    rotuloCampo: texto.labelLarge!,
  );

  final TextStyle valorGrande;
  final TextStyle rotuloCampo;

  @override
  TipografiaDaMarca copyWith({
    final TextStyle? valorGrande,
    final TextStyle? rotuloCampo,
  }) => TipografiaDaMarca(
    valorGrande: valorGrande ?? this.valorGrande,
    rotuloCampo: rotuloCampo ?? this.rotuloCampo,
  );

  @override
  TipografiaDaMarca lerp(final TipografiaDaMarca? other, final double t) {
    if (other == null) return this;
    return TipografiaDaMarca(
      valorGrande: TextStyle.lerp(valorGrande, other.valorGrande, t)!,
      rotuloCampo: TextStyle.lerp(rotuloCampo, other.rotuloCampo, t)!,
    );
  }
}
