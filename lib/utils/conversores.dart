import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();
  @override
  Decimal fromSql(final String fromDb) => Decimal.parse(fromDb);
  @override
  String toSql(final Decimal value) => value.toString();
}

class FaixaAlertaConverter extends TypeConverter<FaixaAlerta, int> {
  const FaixaAlertaConverter();
  @override
  FaixaAlerta fromSql(final int fromDb) =>
      FaixaAlerta.values.firstWhere((final f) => f.percentual == fromDb);
  @override
  int toSql(final FaixaAlerta value) => value.percentual;
}
