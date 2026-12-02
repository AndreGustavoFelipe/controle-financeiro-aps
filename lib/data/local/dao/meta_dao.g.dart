// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meta_dao.dart';

// ignore_for_file: type=lint
mixin _$MetaDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $MetasFinanceirasTable get metasFinanceiras =>
      attachedDatabase.metasFinanceiras;
  $AportesMetaTable get aportesMeta => attachedDatabase.aportesMeta;
  MetaDaoManager get managers => MetaDaoManager(this);
}

class MetaDaoManager {
  final _$MetaDaoMixin _db;
  MetaDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$MetasFinanceirasTableTableManager get metasFinanceiras =>
      $$MetasFinanceirasTableTableManager(
        _db.attachedDatabase,
        _db.metasFinanceiras,
      );
  $$AportesMetaTableTableManager get aportesMeta =>
      $$AportesMetaTableTableManager(_db.attachedDatabase, _db.aportesMeta);
}
