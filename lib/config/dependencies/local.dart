part of '../dependencies.dart';

void _registrarLocal() {
  getIt
    ..registerLazySingleton<AppDatabase>(
      () => AppDatabase(driftDatabase(name: 'app')),
      dispose: (final db) => db.close(),
    )
    ..registerLazySingleton<UsuarioDao>(() => getIt<AppDatabase>().usuarioDao)
    ..registerLazySingleton<CategoriaDao>(
      () => getIt<AppDatabase>().categoriaDao,
    )
    ..registerLazySingleton<LancamentoDao>(
      () => getIt<AppDatabase>().lancamentoDao,
    )
    ..registerLazySingleton<LimiteDao>(() => getIt<AppDatabase>().limiteDao)
    ..registerLazySingleton<AlertaDao>(() => getIt<AppDatabase>().alertaDao)
    ..registerLazySingleton<RecorrenciaDao>(
      () => getIt<AppDatabase>().recorrenciaDao,
    )
    ..registerLazySingleton<OcorrenciaDao>(
      () => getIt<AppDatabase>().ocorrenciaDao,
    )
    ..registerLazySingleton<MetaDao>(() => getIt<AppDatabase>().metaDao);
}
