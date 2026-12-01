import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:decimal/decimal.dart';

typedef Consumo = ({
  Decimal gasto,
  Decimal limite,
  Decimal? percentual,
  FaixaAlerta? faixa,
});

/// Sem categoria, o alerta é do total do mês.
typedef AlertaDoMes = ({String? categoria, FaixaAlerta faixa});

final Decimal _cem = Decimal.fromInt(100);

// Truncado, não arredondado: 79,96% aparece como 79,9%, coerente com o alerta
// de 80% que ainda não saiu.
Decimal? percentualConsumido(final Decimal gasto, final Decimal limite) {
  if (limite <= Decimal.zero) return null;
  return (gasto * _cem / limite)
      .toDecimal(scaleOnInfinitePrecision: 1)
      .truncate(scale: 1);
}

Set<FaixaAlerta> faixasAtingidas(final Decimal gasto, final Decimal limite) {
  if (limite <= Decimal.zero) return const {};
  return {
    for (final faixa in FaixaAlerta.values)
      if (gasto * _cem >= limite * Decimal.fromInt(faixa.percentual)) faixa,
  };
}

Consumo consumoDe(final Decimal gasto, final Decimal limite) => (
  gasto: gasto,
  limite: limite,
  percentual: percentualConsumido(gasto, limite),
  faixa: faixasAtingidas(gasto, limite).lastOrNull,
);

String textoDoAlerta(final AlertaDoMes alerta) {
  final quem = alerta.categoria ?? 'O total do mês';
  return switch (alerta.faixa) {
    FaixaAlerta.oitenta => '$quem atingiu 80% do limite',
    FaixaAlerta.cem => '$quem atingiu o limite',
  };
}

String mensagemComAlertas(
  final String mensagem,
  final Iterable<AlertaDoMes> alertas,
) => [
  mensagem,
  for (final alerta in alertas) '${textoDoAlerta(alerta)}.',
].join(' ');
