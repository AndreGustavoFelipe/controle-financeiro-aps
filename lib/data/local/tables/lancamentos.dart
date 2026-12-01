import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/utils/conversores.dart';
import 'package:drift/drift.dart';

@DataClassName('Lancamento')
class Lancamentos extends Table {
  @override
  String get tableName => 'lancamento';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoriaId => integer().references(Categorias, #id)();
  TextColumn get valor => text().map(const DecimalConverter())();
  DateTimeColumn get dataLancamento => dateTime()();
  TextColumn get descricao => text().withLength(max: 140).nullable()();
}
