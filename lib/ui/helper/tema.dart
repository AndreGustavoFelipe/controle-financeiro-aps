import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/raios.dart';
import 'package:material_ui/material_ui.dart';

const _semente = Color(0xFF4338CA);

enum Tom { neutro, marca, receita, despesa, aviso, bloqueio }

ThemeData temaClaro() => _tema(
  ColorScheme.fromSeed(seedColor: _semente).copyWith(
    primary: const Color(0xFF4338CA),
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFFE0E7FF),
    onPrimaryContainer: const Color(0xFF2E2A85),
    surface: const Color(0xFFF6F7FB),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFF0F2F8),
    surfaceContainer: const Color(0xFFEBEDF4),
    surfaceContainerHigh: const Color(0xFFE5E8F0),
    surfaceContainerHighest: const Color(0xFFDFE2EB),
    onSurface: const Color(0xFF14182B),
    onSurfaceVariant: const Color(0xFF50566C),
    outline: const Color(0xFF767C92),
    outlineVariant: const Color(0xFFD3D7E2),
  ),
  CoresDaMarca.claro,
);

ThemeData temaEscuro() => _tema(
  ColorScheme.fromSeed(
    seedColor: _semente,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFFA5B4FC),
    onPrimary: const Color(0xFF1E1B5C),
    primaryContainer: const Color(0xFF34309A),
    onPrimaryContainer: const Color(0xFFE0E7FF),
    surface: const Color(0xFF0E1120),
    surfaceContainerLowest: const Color(0xFF090B16),
    surfaceContainerLow: const Color(0xFF141728),
    surfaceContainer: const Color(0xFF191C2E),
    surfaceContainerHigh: const Color(0xFF212436),
    surfaceContainerHighest: const Color(0xFF2A2E42),
    onSurface: const Color(0xFFE5E7F2),
    onSurfaceVariant: const Color(0xFFA7ACC2),
    outline: const Color(0xFF80869C),
    outlineVariant: const Color(0xFF3A3F55),
  ),
  CoresDaMarca.escuro,
);

ThemeData _tema(final ColorScheme esquema, final CoresDaMarca cores) {
  final claro = esquema.brightness == Brightness.light;
  // O textTheme do ThemeData vem sem tamanho (a geometria só entra no
  // Theme.of); a tipografia da marca precisa dele completo.
  final textos = _comPesos(
    Typography.englishLike2021.merge(ThemeData(colorScheme: esquema).textTheme),
  );
  final fundoDoCartao = claro
      ? esquema.surfaceContainerLowest
      : esquema.surfaceContainer;
  final fundoDaBarra = claro
      ? esquema.surfaceContainerLowest
      : esquema.surfaceContainerLow;
  final fundoDoCampo = claro
      ? esquema.surfaceContainerLowest
      : esquema.surfaceContainerHigh;
  final corDoSegmento = WidgetStateProperty.resolveWith<Color?>(
    (final estados) => estados.contains(WidgetState.disabled)
        ? esquema.onSurface.withValues(alpha: 0.38)
        : estados.contains(WidgetState.selected)
        ? esquema.onPrimaryContainer
        : esquema.onSurface,
  );
  return ThemeData(
    colorScheme: esquema,
    textTheme: textos,
    scaffoldBackgroundColor: esquema.surface,
    appBarTheme: AppBarThemeData(
      backgroundColor: esquema.surface,
      foregroundColor: esquema.onSurface,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textos.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: fundoDoCartao,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raios.grande),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: fundoDoCampo,
      contentPadding: const EdgeInsets.all(Espacos.medio),
      border: _borda(esquema.outline),
      enabledBorder: _borda(esquema.outline),
      focusedBorder: _borda(esquema.primary, largura: 2),
      errorBorder: _borda(esquema.error),
      focusedErrorBorder: _borda(esquema.error, largura: 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 52),
        textStyle: textos.labelLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 48),
      ),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    // O segmento é um TextButton com tema próprio: o minimumSize não chega
    // até ele, a altura de 48 vem da densidade.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (final estados) =>
              estados.contains(WidgetState.selected) &&
                  !estados.contains(WidgetState.disabled)
              ? esquema.primaryContainer
              : null,
        ),
        foregroundColor: corDoSegmento,
        iconColor: corDoSegmento,
        visualDensity: const VisualDensity(vertical: 2),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: fundoDaBarra,
      elevation: 0,
      indicatorColor: esquema.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (final estados) => IconThemeData(
          size: 24,
          color: estados.contains(WidgetState.selected)
              ? esquema.onPrimaryContainer
              : esquema.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (final estados) => estados.contains(WidgetState.selected)
            ? textos.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
                color: esquema.onSurface,
              )
            : textos.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
                color: esquema.onSurfaceVariant,
              ),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raios.extra),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: fundoDaBarra,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Raios.extra)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: esquema.inverseSurface,
      contentTextStyle: textos.bodyMedium?.copyWith(
        color: esquema.onInverseSurface,
      ),
      actionTextColor: esquema.inversePrimary,
      closeIconColor: esquema.onInverseSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raios.medio),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: esquema.onSurfaceVariant,
      subtitleTextStyle: textos.bodyMedium?.copyWith(
        color: esquema.onSurfaceVariant,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: esquema.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: esquema.surfaceContainerHighest,
    ),
    datePickerTheme: DatePickerThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raios.extra),
      ),
    ),
    extensions: [cores, TipografiaDaMarca.de(textos)],
  );
}

TextTheme _comPesos(final TextTheme texto) => texto.copyWith(
  headlineLarge: texto.headlineLarge?.copyWith(letterSpacing: -0.25),
  headlineMedium: texto.headlineMedium?.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  ),
  headlineSmall: texto.headlineSmall?.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
  ),
  titleLarge: texto.titleLarge?.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  ),
  titleSmall: texto.titleSmall?.copyWith(fontWeight: FontWeight.w600),
  labelLarge: texto.labelLarge?.copyWith(fontWeight: FontWeight.w600),
  labelMedium: texto.labelMedium?.copyWith(fontWeight: FontWeight.w600),
  bodyLarge: texto.bodyLarge?.copyWith(letterSpacing: 0.15),
  bodyMedium: texto.bodyMedium?.copyWith(letterSpacing: 0.15),
);

OutlineInputBorder _borda(final Color cor, {final double largura = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(Raios.medio),
      borderSide: BorderSide(color: cor, width: largura),
    );

extension TemaDaMarca on BuildContext {
  CoresDaMarca get cores => Theme.of(this).extension<CoresDaMarca>()!;
  TipografiaDaMarca get tipografia =>
      Theme.of(this).extension<TipografiaDaMarca>()!;

  List<Color> get paletaDoGrafico => cores.grafico;

  ({Color frente, Color fundo}) tom(final Tom tom) {
    final esquema = Theme.of(this).colorScheme;
    final cores = this.cores;
    return switch (tom) {
      Tom.neutro => (
        frente: esquema.onSurfaceVariant,
        fundo: esquema.surfaceContainerHigh,
      ),
      Tom.marca => (frente: esquema.primary, fundo: esquema.primaryContainer),
      Tom.receita => (frente: cores.receita, fundo: cores.receitaFundo),
      Tom.despesa => (frente: cores.despesa, fundo: cores.despesaFundo),
      Tom.aviso => (frente: cores.aviso, fundo: cores.avisoFundo),
      Tom.bloqueio => (frente: cores.bloqueio, fundo: cores.bloqueioFundo),
    };
  }
}

/// Texto com 4,5:1 ou mais sobre todas as superfícies e sobre o próprio fundo
/// (WCAG AA).
class CoresDaMarca extends ThemeExtension<CoresDaMarca> {
  const CoresDaMarca({
    required this.receita,
    required this.receitaFundo,
    required this.despesa,
    required this.despesaFundo,
    required this.aviso,
    required this.avisoFundo,
    required this.bloqueio,
    required this.bloqueioFundo,
    required this.progressoOk,
    required this.grafico,
  });

  static const claro = CoresDaMarca(
    receita: Color(0xFF16713A),
    receitaFundo: Color(0xFFDDF3E4),
    despesa: Color(0xFFB42318),
    despesaFundo: Color(0xFFFDE6E3),
    aviso: Color(0xFF8A4B00),
    avisoFundo: Color(0xFFFCEBD2),
    bloqueio: Color(0xFFB3261E),
    bloqueioFundo: Color(0xFFFDE6E3),
    progressoOk: Color(0xFF16713A),
    grafico: [
      Color(0xFF4338CA),
      Color(0xFF0F766E),
      Color(0xFFB45309),
      Color(0xFFBE185D),
      Color(0xFF0369A1),
      Color(0xFF7E22CE),
      Color(0xFFC2410C),
      Color(0xFF64748B),
    ],
  );

  static const escuro = CoresDaMarca(
    receita: Color(0xFF6FD99A),
    receitaFundo: Color(0xFF123222),
    despesa: Color(0xFFFF9E95),
    despesaFundo: Color(0xFF3D1A1A),
    aviso: Color(0xFFF5B952),
    avisoFundo: Color(0xFF3A2A0E),
    bloqueio: Color(0xFFFFB4AB),
    bloqueioFundo: Color(0xFF3D1A1A),
    progressoOk: Color(0xFF6FD99A),
    grafico: [
      Color(0xFFA5B4FC),
      Color(0xFF5EEAD4),
      Color(0xFFFCD34D),
      Color(0xFFF9A8D4),
      Color(0xFF7DD3FC),
      Color(0xFFD8B4FE),
      Color(0xFFFDBA74),
      Color(0xFFCBD5E1),
    ],
  );

  final Color receita;
  final Color receitaFundo;
  final Color despesa;
  final Color despesaFundo;
  final Color aviso;
  final Color avisoFundo;
  final Color bloqueio;
  final Color bloqueioFundo;
  final Color progressoOk;

  /// Sem verde nem vermelho: no app eles querem dizer receita e despesa, e a
  /// categoria de despesa não pode parecer receita.
  final List<Color> grafico;

  @override
  CoresDaMarca copyWith({
    final Color? receita,
    final Color? receitaFundo,
    final Color? despesa,
    final Color? despesaFundo,
    final Color? aviso,
    final Color? avisoFundo,
    final Color? bloqueio,
    final Color? bloqueioFundo,
    final Color? progressoOk,
    final List<Color>? grafico,
  }) => CoresDaMarca(
    receita: receita ?? this.receita,
    receitaFundo: receitaFundo ?? this.receitaFundo,
    despesa: despesa ?? this.despesa,
    despesaFundo: despesaFundo ?? this.despesaFundo,
    aviso: aviso ?? this.aviso,
    avisoFundo: avisoFundo ?? this.avisoFundo,
    bloqueio: bloqueio ?? this.bloqueio,
    bloqueioFundo: bloqueioFundo ?? this.bloqueioFundo,
    progressoOk: progressoOk ?? this.progressoOk,
    grafico: grafico ?? this.grafico,
  );

  @override
  CoresDaMarca lerp(final CoresDaMarca? other, final double t) {
    if (other == null) return this;
    return CoresDaMarca(
      receita: Color.lerp(receita, other.receita, t)!,
      receitaFundo: Color.lerp(receitaFundo, other.receitaFundo, t)!,
      despesa: Color.lerp(despesa, other.despesa, t)!,
      despesaFundo: Color.lerp(despesaFundo, other.despesaFundo, t)!,
      aviso: Color.lerp(aviso, other.aviso, t)!,
      avisoFundo: Color.lerp(avisoFundo, other.avisoFundo, t)!,
      bloqueio: Color.lerp(bloqueio, other.bloqueio, t)!,
      bloqueioFundo: Color.lerp(bloqueioFundo, other.bloqueioFundo, t)!,
      progressoOk: Color.lerp(progressoOk, other.progressoOk, t)!,
      grafico: [
        for (var i = 0; i < grafico.length && i < other.grafico.length; i++)
          Color.lerp(grafico[i], other.grafico[i], t)!,
      ],
    );
  }
}

class TipografiaDaMarca extends ThemeExtension<TipografiaDaMarca> {
  const TipografiaDaMarca({
    required this.valorGrande,
    required this.valorMedio,
    required this.valor,
    required this.rotuloCampo,
    required this.tituloDeSecao,
  });

  factory TipografiaDaMarca.de(final TextTheme texto) => TipografiaDaMarca(
    valorGrande: texto.displaySmall!.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      fontFeatures: _tabulares,
    ),
    valorMedio: texto.titleLarge!.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: _tabulares,
    ),
    valor: texto.titleMedium!.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: _tabulares,
    ),
    rotuloCampo: texto.labelLarge!.copyWith(fontWeight: FontWeight.w600),
    tituloDeSecao: texto.titleMedium!.copyWith(fontWeight: FontWeight.w600),
  );

  static const _tabulares = [FontFeature.tabularFigures()];

  final TextStyle valorGrande;
  final TextStyle valorMedio;
  final TextStyle valor;
  final TextStyle rotuloCampo;
  final TextStyle tituloDeSecao;

  @override
  TipografiaDaMarca copyWith({
    final TextStyle? valorGrande,
    final TextStyle? valorMedio,
    final TextStyle? valor,
    final TextStyle? rotuloCampo,
    final TextStyle? tituloDeSecao,
  }) => TipografiaDaMarca(
    valorGrande: valorGrande ?? this.valorGrande,
    valorMedio: valorMedio ?? this.valorMedio,
    valor: valor ?? this.valor,
    rotuloCampo: rotuloCampo ?? this.rotuloCampo,
    tituloDeSecao: tituloDeSecao ?? this.tituloDeSecao,
  );

  @override
  TipografiaDaMarca lerp(final TipografiaDaMarca? other, final double t) {
    if (other == null) return this;
    return TipografiaDaMarca(
      valorGrande: TextStyle.lerp(valorGrande, other.valorGrande, t)!,
      valorMedio: TextStyle.lerp(valorMedio, other.valorMedio, t)!,
      valor: TextStyle.lerp(valor, other.valor, t)!,
      rotuloCampo: TextStyle.lerp(rotuloCampo, other.rotuloCampo, t)!,
      tituloDeSecao: TextStyle.lerp(tituloDeSecao, other.tituloDeSecao, t)!,
    );
  }
}
