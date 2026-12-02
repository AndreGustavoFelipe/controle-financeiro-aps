import 'package:controle_financeiro/data/local/tables/metas_financeiras.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('AporteMeta')
class AportesMeta extends Table {
  @override
  String get tableName => 'aporte_meta';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get metaId => integer().references(
    MetasFinanceiras,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get valor => text().map(const DecimalConverter())();
  DateTimeColumn get dataAporte => dateTime()();
}
