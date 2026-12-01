part of '../dependencies.dart';

void _registrarServices() {
  getIt
    ..registerLazySingleton<SessaoService>(
      () => SessaoService(cofre: getIt<CofreSeguro>()),
    )
    ..registerLazySingleton<ContaService>(
      () => ContaService(
        db: getIt<AppDatabase>(),
        usuarios: getIt<UsuarioDao>(),
        categorias: getIt<CategoriaDao>(),
        sessao: getIt<SessaoService>(),
      ),
    )
    ..registerLazySingleton<LancamentoService>(
      () => LancamentoService(
        lancamentos: getIt<LancamentoDao>(),
        categorias: getIt<CategoriaDao>(),
        db: getIt<AppDatabase>(),
        sessao: getIt<SessaoService>(),
      ),
    );
}
