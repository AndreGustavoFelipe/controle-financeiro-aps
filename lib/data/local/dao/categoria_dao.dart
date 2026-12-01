import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:drift/drift.dart';

part 'categoria_dao.g.dart';

@DriftAccessor(tables: [Categorias])
class CategoriaDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriaDaoMixin {
  CategoriaDao(super.db);

  Future<void> inserirVarias(final List<CategoriasCompanion> registros) =>
      batch((final lote) => lote.insertAll(categorias, registros));
}
