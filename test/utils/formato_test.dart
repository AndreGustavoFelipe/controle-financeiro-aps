import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('formatarMoeda', () {
    test('zero, centavos, milhares e negativo', () {
      expect(formatarMoeda(Decimal.zero), r'R$ 0,00');
      expect(formatarMoeda(_d('1234.5')), r'R$ 1.234,50');
      expect(formatarMoeda(_d('1000000')), r'R$ 1.000.000,00');
      expect(formatarMoeda(_d('-1234.56')), r'-R$ 1.234,56');
      expect(formatarMoeda(_d('999.99')), r'R$ 999,99');
    });

    test('arredonda para centavos sem virar -R\$ 0,00', () {
      expect(formatarMoeda(_d('0.005')), r'R$ 0,01');
      expect(formatarMoeda(_d('-0.001')), r'R$ 0,00');
    });

    test('o valor máximo não perde precisão', () {
      expect(formatarMoeda(_d('9999999999.99')), r'R$ 9.999.999.999,99');
    });
  });

  test('formatarValor sem o símbolo, e o lerDecimal lê de volta', () {
    expect(formatarValor(_d('1234.5')), '1.234,50');
    expect(formatarValor(_d('80')), '80,00');
    expect(lerDecimal(formatarValor(_d('9999999999.99'))), _d('9999999999.99'));
  });

  test('formatarPercentual com uma casa e vírgula', () {
    expect(formatarPercentual(_d('80')), '80,0%');
    expect(formatarPercentual(_d('79.9')), '79,9%');
    expect(formatarPercentual(_d('125')), '125,0%');
  });

  group('lerDecimal', () {
    test('aceita o formato brasileiro', () {
      expect(lerDecimal('1.234,56'), _d('1234.56'));
      expect(lerDecimal('1234,56'), _d('1234.56'));
      expect(lerDecimal('10'), _d('10'));
      expect(lerDecimal('10,5'), _d('10.5'));
      expect(lerDecimal(' 7 '), _d('7'));
      expect(lerDecimal('10,'), _d('10'));
      expect(lerDecimal('1.000.000'), _d('1000000'));
    });

    test('lê mais de 2 casas para a validação recusar', () {
      expect(lerDecimal('10,555'), _d('10.555'));
      expect(lerDecimal('10,555')!.scale, 3);
    });

    test('rejeita texto inválido', () {
      for (final texto in [
        '',
        'abc',
        '10.5',
        '1.23',
        '12.34,5',
        '-5',
        ',5',
        '1,2,3',
        r'R$ 10',
      ]) {
        expect(lerDecimal(texto), isNull, reason: texto);
      }
    });
  });

  test('formatarData no padrão dd/MM/aaaa', () {
    expect(formatarData(DateTime(2026, 12, 1)), '01/12/2026');
  });

  test('formatarMes por extenso', () {
    expect(formatarMes(DateTime(2026, 12)), 'dezembro de 2026');
    expect(formatarMes(DateTime(2027, 3, 15)), 'março de 2027');
  });

  test('formatarMesCurto com três letras, sem ponto', () {
    expect(formatarMesCurto(DateTime(2026, 12)), 'dez');
    expect(formatarMesCurto(DateTime(2027, 3)), 'mar');
  });
}
