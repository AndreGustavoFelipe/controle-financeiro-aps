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
    ..registerLazySingleton<OrcamentoService>(
      () => OrcamentoService(
        limites: getIt<LimiteDao>(),
        alertas: getIt<AlertaDao>(),
        lancamentos: getIt<LancamentoDao>(),
        categorias: getIt<CategoriaDao>(),
        db: getIt<AppDatabase>(),
        sessao: getIt<SessaoService>(),
      ),
    )
    ..registerLazySingleton<LancamentoService>(
      () => LancamentoService(
        lancamentos: getIt<LancamentoDao>(),
        categorias: getIt<CategoriaDao>(),
        db: getIt<AppDatabase>(),
        sessao: getIt<SessaoService>(),
        orcamento: getIt<OrcamentoService>(),
      ),
    )
    ..registerLazySingleton<AnaliseService>(
      () => AnaliseService(
        lancamentos: getIt<LancamentoDao>(),
        alertas: getIt<AlertaDao>(),
        sessao: getIt<SessaoService>(),
      ),
    );
}
