import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  test('saldo é receitas menos despesas, e pode ficar negativo', () {
    expect(saldo(_d('1000'), _d('250.50')), _d('749.50'));
    expect(saldo(_d('100'), _d('100.01')), _d('-0.01'));
  });

  test('soma cada tipo em separado', () {
    final dia = DateTime(2026, 12, 1);
    final totais = totaisPorTipo([
      (data: dia, valor: _d('3000'), tipo: TipoLancamento.receita),
      (data: dia, valor: _d('0.10'), tipo: TipoLancamento.despesa),
      (data: dia, valor: _d('0.20'), tipo: TipoLancamento.despesa),
      (data: dia, valor: _d('150'), tipo: TipoLancamento.receita),
    ]);

    expect(totais.receitas, _d('3150'));
    expect(totais.despesas, _d('0.30'));
  });

  test('sem lançamentos, tudo zero', () {
    final totais = totaisPorTipo(const []);

    expect(totais.receitas, Decimal.zero);
    expect(totais.despesas, Decimal.zero);
  });
}
