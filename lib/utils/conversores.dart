import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();
  @override
  Decimal fromSql(final String fromDb) => Decimal.parse(fromDb);
  @override
  String toSql(final Decimal value) => value.toString();
}
