import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:decimal/decimal.dart';

typedef ValorDoTipo = ({DateTime data, Decimal valor, TipoLancamento tipo});

typedef TotaisPorTipo = ({Decimal receitas, Decimal despesas});

Decimal saldo(final Decimal receitas, final Decimal despesas) =>
    receitas - despesas;

TotaisPorTipo totaisPorTipo(final Iterable<ValorDoTipo> lancamentos) {
  var receitas = Decimal.zero;
  var despesas = Decimal.zero;
  for (final (:valor, :tipo, data: _) in lancamentos) {
    switch (tipo) {
      case TipoLancamento.receita:
        receitas += valor;
      case TipoLancamento.despesa:
        despesas += valor;
    }
  }
  return (receitas: receitas, despesas: despesas);
}
