// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alerta_dao.dart';

// ignore_for_file: type=lint
mixin _$AlertaDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $CategoriasTable get categorias => attachedDatabase.categorias;
  $AlertasTable get alertas => attachedDatabase.alertas;
  AlertaDaoManager get managers => AlertaDaoManager(this);
}

class AlertaDaoManager {
  final _$AlertaDaoMixin _db;
  AlertaDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db.attachedDatabase, _db.categorias);
  $$AlertasTableTableManager get alertas =>
      $$AlertasTableTableManager(_db.attachedDatabase, _db.alertas);
}
