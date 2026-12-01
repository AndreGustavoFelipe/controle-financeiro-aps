import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/usuarios.dart';
import 'package:drift/drift.dart';

part 'usuario_dao.g.dart';

@DriftAccessor(tables: [Usuarios])
class UsuarioDao extends DatabaseAccessor<AppDatabase> with _$UsuarioDaoMixin {
  UsuarioDao(super.db);

  Future<int> inserir(final UsuariosCompanion registro) =>
      into(usuarios).insert(registro);

  Future<Usuario?> porEmail(final String email) => (select(
    usuarios,
  )..where((final t) => t.email.equals(email))).getSingleOrNull();

  Future<Usuario?> porId(final int id) =>
      (select(usuarios)..where((final t) => t.id.equals(id))).getSingleOrNull();
}
