import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  group('percentualConsumido', () {
    test('uma casa, truncada', () {
      expect(percentualConsumido(_d('80'), _d('100')), _d('80'));
      expect(percentualConsumido(_d('1'), _d('3')), _d('33.3'));
      expect(percentualConsumido(_d('79.96'), _d('100')), _d('79.9'));
      expect(percentualConsumido(_d('250'), _d('200')), _d('125'));
      expect(percentualConsumido(Decimal.zero, _d('50')), Decimal.zero);
    });

    test('limite zero não tem percentual', () {
      expect(percentualConsumido(_d('10'), Decimal.zero), isNull);
    });
  });

  group('faixasAtingidas', () {
    test(
      'abaixo de 80% nenhuma, de 80% a 100% uma, de 100% em diante as duas',
      () {
        expect(faixasAtingidas(_d('79.99'), _d('100')), isEmpty);
        expect(faixasAtingidas(_d('80'), _d('100')), {FaixaAlerta.oitenta});
        expect(faixasAtingidas(_d('99.99'), _d('100')), {FaixaAlerta.oitenta});
        expect(faixasAtingidas(_d('100'), _d('100')), {
          FaixaAlerta.oitenta,
          FaixaAlerta.cem,
        });
        expect(faixasAtingidas(_d('300'), _d('100')), {
          FaixaAlerta.oitenta,
          FaixaAlerta.cem,
        });
      },
    );

    test('limite zero não gera faixa', () {
      expect(faixasAtingidas(_d('10'), Decimal.zero), isEmpty);
    });
  });

  test('o consumo traz a faixa mais alta', () {
    expect(consumoDe(_d('10'), _d('100')).faixa, isNull);
    expect(consumoDe(_d('85'), _d('100')).faixa, FaixaAlerta.oitenta);
    expect(consumoDe(_d('120'), _d('100')).faixa, FaixaAlerta.cem);
  });

  test('o texto do alerta da categoria e do total', () {
    expect(
      textoDoAlerta((categoria: 'Alimentação', faixa: FaixaAlerta.oitenta)),
      'Alimentação atingiu 80% do limite',
    );
    expect(
      textoDoAlerta((categoria: null, faixa: FaixaAlerta.cem)),
      'O total do mês atingiu o limite',
    );
    expect(
      mensagemComAlertas('Lançamento registrado.', [
        (categoria: 'Lazer', faixa: FaixaAlerta.cem),
      ]),
      'Lançamento registrado. Lazer atingiu o limite.',
    );
    expect(mensagemComAlertas('Limites salvos.', const []), 'Limites salvos.');
  });

  test('a faixa é gravada como 80 e 100', () {
    const conversor = FaixaAlertaConverter();
    expect(conversor.toSql(FaixaAlerta.oitenta), 80);
    expect(conversor.toSql(FaixaAlerta.cem), 100);
    expect(conversor.fromSql(80), FaixaAlerta.oitenta);
    expect(conversor.fromSql(100), FaixaAlerta.cem);
    expect(FaixaAlerta.oitenta.rotulo, '80% do limite');
    expect(FaixaAlerta.cem.rotulo, 'Limite atingido');
  });
}
