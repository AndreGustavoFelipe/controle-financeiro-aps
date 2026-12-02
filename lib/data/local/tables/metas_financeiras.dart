import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('MetaFinanceira')
class MetasFinanceiras extends Table {
  @override
  String get tableName => 'meta_financeira';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get titulo => text().withLength(min: 1, max: 100)();
  TextColumn get valorAlvo => text().map(const DecimalConverter())();
  DateTimeColumn get prazo => dateTime().nullable()();
}
