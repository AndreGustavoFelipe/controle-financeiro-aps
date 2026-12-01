import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/usuario_dao.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Usuarios, Categorias], daos: [UsuarioDao, CategoriaDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (final m) => m.createAll(),
    onUpgrade: (final m, final de, final para) async {
      // um passo por versão; nunca editar um passo antigo:
      if (de < 2) {
        await m.createTable(usuarios);
        await m.createTable(categorias);
      }
    },
    beforeOpen: (final detalhes) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
