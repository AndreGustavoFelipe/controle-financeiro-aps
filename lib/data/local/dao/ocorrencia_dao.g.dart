// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ocorrencia_dao.dart';

// ignore_for_file: type=lint
mixin _$OcorrenciaDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsuariosTable get usuarios => attachedDatabase.usuarios;
  $CategoriasTable get categorias => attachedDatabase.categorias;
  $RecorrenciasTable get recorrencias => attachedDatabase.recorrencias;
  $LancamentosTable get lancamentos => attachedDatabase.lancamentos;
  $OcorrenciasRecorrenciaTable get ocorrenciasRecorrencia =>
      attachedDatabase.ocorrenciasRecorrencia;
  OcorrenciaDaoManager get managers => OcorrenciaDaoManager(this);
}

class OcorrenciaDaoManager {
  final _$OcorrenciaDaoMixin _db;
  OcorrenciaDaoManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db.attachedDatabase, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db.attachedDatabase, _db.categorias);
  $$RecorrenciasTableTableManager get recorrencias =>
      $$RecorrenciasTableTableManager(_db.attachedDatabase, _db.recorrencias);
  $$LancamentosTableTableManager get lancamentos =>
      $$LancamentosTableTableManager(_db.attachedDatabase, _db.lancamentos);
  $$OcorrenciasRecorrenciaTableTableManager get ocorrenciasRecorrencia =>
      $$OcorrenciasRecorrenciaTableTableManager(
        _db.attachedDatabase,
        _db.ocorrenciasRecorrencia,
      );
}
