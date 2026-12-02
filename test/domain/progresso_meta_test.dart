import 'package:controle_financeiro/domain/model/progresso_meta.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Decimal d(final String valor) => Decimal.parse(valor);

  test('progresso é a soma dos aportes sobre o valor-alvo', () {
    expect(progressoDaMeta(d('0'), d('200')), d('0'));
    expect(progressoDaMeta(d('100'), d('200')), d('50'));
    expect(progressoDaMeta(d('200'), d('200')), d('100'));
    expect(progressoDaMeta(d('240'), d('200')), d('120'));
  });

  test('o progresso tem 1 casa, truncada', () {
    expect(progressoDaMeta(d('1'), d('3')), d('33.3'));
    expect(progressoDaMeta(d('2999.88'), d('3000')), d('99.9'));
  });

  test('o que falta nunca é negativo', () {
    expect(faltaParaMeta(d('30'), d('100')), d('70'));
    expect(faltaParaMeta(d('100'), d('100')), Decimal.zero);
    expect(faltaParaMeta(d('150'), d('100')), Decimal.zero);
  });
}
