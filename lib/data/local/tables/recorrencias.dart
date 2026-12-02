import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('Recorrencia')
class Recorrencias extends Table {
  @override
  String get tableName => 'recorrencia';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoriaId => integer().references(Categorias, #id)();
  TextColumn get descricao => text().withLength(min: 1, max: 140)();
  TextColumn get valor => text().map(const DecimalConverter())();
  TextColumn get periodicidade => textEnum<Periodicidade>()();
  DateTimeColumn get dataInicio => dateTime()();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();
}
