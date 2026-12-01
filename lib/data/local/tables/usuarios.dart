import 'package:drift/drift.dart';

@DataClassName('Usuario')
class Usuarios extends Table {
  @override
  String get tableName => 'usuario';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().withLength(min: 1, max: 120)();
  TextColumn get email => text().withLength(min: 1, max: 150).unique()();
  TextColumn get senhaHash => text().withLength(min: 1, max: 255)();
  DateTimeColumn get consentimentoEm => dateTime()();
}
