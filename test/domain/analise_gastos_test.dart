import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

ValorDoTipo _despesa(
  final int categoriaId,
  final String valor,
  final DateTime data,
) => (
  categoriaId: categoriaId,
  data: data,
  valor: _d(valor),
  tipo: TipoLancamento.despesa,
);

ValorDoTipo _receita(final String valor, final DateTime data) => (
  categoriaId: 99,
  data: data,
  valor: _d(valor),
  tipo: TipoLancamento.receita,
);

void main() {
  test('saldo é receitas menos despesas, e pode ficar negativo', () {
    expect(saldo(_d('1000'), _d('250.50')), _d('749.50'));
    expect(saldo(_d('100'), _d('100.01')), _d('-0.01'));
  });

  test('soma cada tipo em separado', () {
    final dia = DateTime(2026, 12, 1);
    final totais = totaisPorTipo([
      _receita('3000', dia),
      _despesa(1, '0.10', dia),
      _despesa(2, '0.20', dia),
      _receita('150', dia),
    ]);

    expect(totais.receitas, _d('3150'));
    expect(totais.despesas, _d('0.30'));
  });

  test('sem lançamentos, tudo zero', () {
    final totais = totaisPorTipo(const []);

    expect(totais.receitas, Decimal.zero);
    expect(totais.despesas, Decimal.zero);
  });

  group('variação', () {
    test('aumento e queda em %, com 1 casa', () {
      expect(variacao(_d('125'), _d('100')), _d('25'));
      expect(variacao(_d('50'), _d('100')), _d('-50'));
      expect(variacao(_d('100'), _d('300')), _d('-66.7'));
      expect(variacao(_d('100'), _d('100')), Decimal.zero);
    });

    test('sem gasto no mês anterior não há base', () {
      expect(variacao(_d('80'), Decimal.zero), isNull);
      expect(variacao(Decimal.zero, Decimal.zero), isNull);
    });

    test('sem gasto neste mês é -100%', () {
      expect(variacao(Decimal.zero, _d('40')), _d('-100'));
    });

    test('a metade arredonda para longe do zero', () {
      expect(variacao(_d('112.25'), _d('100')), _d('12.3'));
      expect(variacao(_d('87.75'), _d('100')), _d('-12.3'));
    });
  });

  test('participação no total, com 1 casa; total zero dá zero', () {
    expect(participacao(_d('1'), _d('3')), _d('33.3'));
    expect(participacao(_d('2'), _d('3')), _d('66.7'));
    expect(participacao(_d('10'), Decimal.zero), Decimal.zero);
  });

  test('os últimos meses vão do mais antigo ao atual, virando o ano', () {
    expect(ultimosMeses(DateTime(2027, 2, 15), 6), [
      DateTime(2026, 9),
      DateTime(2026, 10),
      DateTime(2026, 11),
      DateTime(2026, 12),
      DateTime(2027),
      DateTime(2027, 2),
    ]);
  });

  test('despesas por categoria ignoram as receitas', () {
    final dia = DateTime(2026, 12, 3);
    expect(
      despesasPorCategoria([
        _despesa(1, '10', dia),
        _despesa(2, '5', dia),
        _despesa(1, '2.50', dia),
        _receita('1000', dia),
      ]),
      {1: _d('12.50'), 2: _d('5')},
    );
  });

  test('totais por mês trazem também o mês vazio', () {
    final meses = ultimosMeses(DateTime(2026, 12), 3);
    final totais = totaisPorMes([
      _receita('100', DateTime(2026, 10, 31)),
      _despesa(1, '30', DateTime(2026, 12)),
      _despesa(1, '999', DateTime(2026, 9, 30)),
    ], meses);

    expect(totais.map((final t) => t.mes), meses);
    expect(totais[0].receitas, _d('100'));
    expect(totais[0].despesas, Decimal.zero);
    expect(totais[1].receitas, Decimal.zero);
    expect(totais[1].despesas, Decimal.zero);
    expect(totais[2].despesas, _d('30'));
  });

  test('a comparação junta as categorias dos dois meses', () {
    final comparacao = compararComMesAnterior(
      {1: _d('125'), 2: _d('80')},
      {1: _d('100'), 3: _d('40')},
    );

    expect(comparacao, hasLength(3));
    final porId = {for (final c in comparacao) c.categoriaId: c};
    expect(porId[1]!.variacao, _d('25'));
    expect(porId[2]!.anterior, Decimal.zero);
    expect(porId[2]!.variacao, isNull);
    expect(porId[3]!.atual, Decimal.zero);
    expect(porId[3]!.variacao, _d('-100'));
  });
}
