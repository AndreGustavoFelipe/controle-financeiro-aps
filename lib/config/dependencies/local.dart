part of '../dependencies.dart';

void _registrarLocal() {
  getIt.registerLazySingleton<AppDatabase>(
    () => AppDatabase(driftDatabase(name: 'app')),
    dispose: (final db) => db.close(),
  );
}
