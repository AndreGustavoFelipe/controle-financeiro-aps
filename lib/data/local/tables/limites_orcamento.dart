import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('LimiteOrcamento')
class LimitesOrcamento extends Table {
  @override
  String get tableName => 'limite_orcamento';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoriaId => integer().references(Categorias, #id)();
  DateTimeColumn get competencia => dateTime()();
  TextColumn get limite => text().map(const DecimalConverter())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {usuarioId, categoriaId, competencia},
  ];
}
