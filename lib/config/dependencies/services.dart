part of '../dependencies.dart';

void _registrarServices() {
  getIt
    ..registerLazySingleton<SessaoService>(
      () => SessaoService(cofre: getIt<CofreSeguro>()),
    )
    ..registerLazySingleton<DadosExemploService>(
      () => DadosExemploService(
        categorias: getIt<CategoriaDao>(),
        lancamentos: getIt<LancamentoDao>(),
        limites: getIt<LimiteDao>(),
        orcamento: getIt<OrcamentoService>(),
      ),
    )
    ..registerLazySingleton<ContaService>(
      () => ContaService(
        db: getIt<AppDatabase>(),
        usuarios: getIt<UsuarioDao>(),
        categorias: getIt<CategoriaDao>(),
        sessao: getIt<SessaoService>(),
        dadosExemplo: ambiente == Ambiente.demo
            ? getIt<DadosExemploService>()
            : null,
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
    ..registerLazySingleton<CategoriaService>(
      () => CategoriaService(
        dao: getIt<CategoriaDao>(),
        sessao: getIt<SessaoService>(),
      ),
    )
    ..registerLazySingleton<AnaliseService>(
      () => AnaliseService(
        lancamentos: getIt<LancamentoDao>(),
        categorias: getIt<CategoriaDao>(),
        alertas: getIt<AlertaDao>(),
        sessao: getIt<SessaoService>(),
      ),
    )
    ..registerLazySingleton<RecorrenciaService>(
      () => RecorrenciaService(
        recorrencias: getIt<RecorrenciaDao>(),
        ocorrencias: getIt<OcorrenciaDao>(),
        lancamentos: getIt<LancamentoDao>(),
        categorias: getIt<CategoriaDao>(),
        orcamento: getIt<OrcamentoService>(),
        db: getIt<AppDatabase>(),
        sessao: getIt<SessaoService>(),
      ),
    )
    ..registerLazySingleton<MetaService>(
      () => MetaService(dao: getIt<MetaDao>(), sessao: getIt<SessaoService>()),
    );
}
