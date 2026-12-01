// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'limite_dao.dart';

// ignore_for_file: type=lint
mixin _$LimiteDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $CategoriasTable get categorias => attachedDatabase.categorias;
  $LimitesOrcamentoTable get limitesOrcamento =>
      attachedDatabase.limitesOrcamento;
  LimiteDaoManager get managers => LimiteDaoManager(this);
}

class LimiteDaoManager {
  final _$LimiteDaoMixin _db;
  LimiteDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db.attachedDatabase, _db.categorias);
  $$LimitesOrcamentoTableTableManager get limitesOrcamento =>
      $$LimitesOrcamentoTableTableManager(
        _db.attachedDatabase,
        _db.limitesOrcamento,
      );
}
