import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('Alerta')
class Alertas extends Table {
  @override
  String get tableName => 'alerta';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoriaId =>
      integer().nullable().references(Categorias, #id)();
  DateTimeColumn get competencia => dateTime()();
  IntColumn get faixa => integer().map(const FaixaAlertaConverter())();
  DateTimeColumn get geradoEm => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {usuarioId, competencia, categoriaId, faixa},
  ];
}
