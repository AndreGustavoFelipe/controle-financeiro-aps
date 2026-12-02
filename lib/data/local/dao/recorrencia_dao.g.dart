// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recorrencia_dao.dart';

// ignore_for_file: type=lint
mixin _$RecorrenciaDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $CategoriasTable get categorias => attachedDatabase.categorias;
  $RecorrenciasTable get recorrencias => attachedDatabase.recorrencias;
  RecorrenciaDaoManager get managers => RecorrenciaDaoManager(this);
}

class RecorrenciaDaoManager {
  final _$RecorrenciaDaoMixin _db;
  RecorrenciaDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db.attachedDatabase, _db.categorias);
  $$RecorrenciasTableTableManager get recorrencias =>
      $$RecorrenciasTableTableManager(_db.attachedDatabase, _db.recorrencias);
}
