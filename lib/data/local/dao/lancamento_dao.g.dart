// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lancamento_dao.dart';

// ignore_for_file: type=lint
mixin _$LancamentoDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $CategoriasTable get categorias => attachedDatabase.categorias;
  $LancamentosTable get lancamentos => attachedDatabase.lancamentos;
  LancamentoDaoManager get managers => LancamentoDaoManager(this);
}

class LancamentoDaoManager {
  final _$LancamentoDaoMixin _db;
  LancamentoDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db.attachedDatabase, _db.categorias);
  $$LancamentosTableTableManager get lancamentos =>
      $$LancamentosTableTableManager(_db.attachedDatabase, _db.lancamentos);
}
