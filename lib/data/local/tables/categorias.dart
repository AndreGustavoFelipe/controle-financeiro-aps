import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:drift/drift.dart';

@DataClassName('Categoria')
class Categorias extends Table {
  @override
  String get tableName => 'categoria';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get usuarioId =>
      integer().references(Usuarios, #id, onDelete: KeyAction.cascade)();
  TextColumn get nome => text().withLength(min: 1, max: 60)();
  TextColumn get tipo => textEnum<TipoLancamento>()();
  BoolColumn get ativa => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {usuarioId, nome, tipo},
  ];
}
