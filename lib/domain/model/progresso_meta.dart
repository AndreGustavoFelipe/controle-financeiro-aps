import 'package:decimal/decimal.dart';

final Decimal _cem = Decimal.fromInt(100);

// Truncado: 99,96% aparece 99,9%, e os 100% só chegam com a meta atingida.
Decimal progressoDaMeta(final Decimal somaAportes, final Decimal valorAlvo) {
  if (valorAlvo <= Decimal.zero) return Decimal.zero;
  return (somaAportes * _cem / valorAlvo)
      .toDecimal(scaleOnInfinitePrecision: 1)
      .truncate(scale: 1);
}

Decimal faltaParaMeta(final Decimal somaAportes, final Decimal valorAlvo) {
  final falta = valorAlvo - somaAportes;
  return falta > Decimal.zero ? falta : Decimal.zero;
}
