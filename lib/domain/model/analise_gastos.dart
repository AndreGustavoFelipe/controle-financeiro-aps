import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:decimal/decimal.dart';

typedef ValorDoTipo = ({
  int categoriaId,
  DateTime data,
  Decimal valor,
  TipoLancamento tipo,
});

typedef TotaisPorTipo = ({Decimal receitas, Decimal despesas});

typedef TotaisDoMes = ({DateTime mes, Decimal receitas, Decimal despesas});

/// Variação nula = sem base de comparação.
typedef ComparacaoPorCategoria = ({
  int categoriaId,
  Decimal atual,
  Decimal anterior,
  Decimal? variacao,
});

Decimal saldo(final Decimal receitas, final Decimal despesas) =>
    receitas - despesas;

TotaisPorTipo totaisPorTipo(final Iterable<ValorDoTipo> lancamentos) {
  var receitas = Decimal.zero;
  var despesas = Decimal.zero;
  for (final (:valor, :tipo, data: _, categoriaId: _) in lancamentos) {
    switch (tipo) {
      case TipoLancamento.receita:
        receitas += valor;
      case TipoLancamento.despesa:
        despesas += valor;
    }
  }
  return (receitas: receitas, despesas: despesas);
}

Decimal? variacao(final Decimal atual, final Decimal anterior) {
  if (anterior == Decimal.zero) return null;
  return _percentual(atual - anterior, anterior);
}

/// Quanto [valor] é do [total], em %; total zero dá zero.
Decimal participacao(final Decimal valor, final Decimal total) {
  if (total == Decimal.zero) return Decimal.zero;
  return _percentual(valor, total);
}

List<DateTime> ultimosMeses(final DateTime competencia, final int quantidade) =>
    [
      for (var atras = quantidade - 1; atras >= 0; atras--)
        DateTime(competencia.year, competencia.month - atras),
    ];

Map<int, Decimal> despesasPorCategoria(
  final Iterable<ValorDoTipo> lancamentos,
) {
  final somas = <int, Decimal>{};
  for (final lancamento in lancamentos) {
    if (lancamento.tipo != TipoLancamento.despesa) continue;
    somas.update(
      lancamento.categoriaId,
      (final soma) => soma + lancamento.valor,
      ifAbsent: () => lancamento.valor,
    );
  }
  return somas;
}

/// Um item por mês de [meses], inclusive o mês sem lançamento.
List<TotaisDoMes> totaisPorMes(
  final Iterable<ValorDoTipo> lancamentos,
  final List<DateTime> meses,
) {
  final porMes = {for (final mes in meses) _chaveDoMes(mes): <ValorDoTipo>[]};
  for (final lancamento in lancamentos) {
    porMes[_chaveDoMes(lancamento.data)]?.add(lancamento);
  }
  return [
    for (final mes in meses) _totaisDoMes(mes, porMes[_chaveDoMes(mes)]!),
  ];
}

/// Só as categorias com gasto em algum dos dois meses.
List<ComparacaoPorCategoria> compararComMesAnterior(
  final Map<int, Decimal> atual,
  final Map<int, Decimal> anterior,
) {
  final comparacao = <ComparacaoPorCategoria>[];
  for (final categoriaId in {...atual.keys, ...anterior.keys}) {
    final doMes = atual[categoriaId] ?? Decimal.zero;
    final doAnterior = anterior[categoriaId] ?? Decimal.zero;
    if (doMes == Decimal.zero && doAnterior == Decimal.zero) continue;
    comparacao.add((
      categoriaId: categoriaId,
      atual: doMes,
      anterior: doAnterior,
      variacao: variacao(doMes, doAnterior),
    ));
  }
  return comparacao;
}

TotaisDoMes _totaisDoMes(
  final DateTime mes,
  final List<ValorDoTipo> lancamentos,
) {
  final totais = totaisPorTipo(lancamentos);
  return (
    mes: DateTime(mes.year, mes.month),
    receitas: totais.receitas,
    despesas: totais.despesas,
  );
}

int _chaveDoMes(final DateTime data) => data.year * 12 + data.month;

// O round do Rational leva a metade para longe do zero: -12,25% vira -12,3%.
Decimal _percentual(final Decimal parte, final Decimal base) =>
    Decimal.fromBigInt(
      (parte * Decimal.fromInt(1000) / base).round(),
    ).shift(-1);
