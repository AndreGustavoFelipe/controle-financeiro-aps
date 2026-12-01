part of '../dependencies.dart';

void _registrarViewModels() {
  getIt
    ..registerFactory<CadastroViewModel>(
      () => CadastroViewModel(servico: getIt<ContaService>()),
    )
    ..registerFactory<EntrarViewModel>(
      () => EntrarViewModel(servico: getIt<ContaService>()),
    )
    ..registerFactory<MaisViewModel>(
      () => MaisViewModel(servico: getIt<ContaService>()),
    )
    ..registerFactory<LancamentosViewModel>(
      () => LancamentosViewModel(servico: getIt<LancamentoService>()),
    )
    ..registerFactory<LancamentoViewModel>(
      () => LancamentoViewModel(servico: getIt<LancamentoService>()),
    )
    ..registerFactory<OrcamentoViewModel>(
      () => OrcamentoViewModel(servico: getIt<OrcamentoService>()),
    )
    ..registerFactory<PainelViewModel>(
      () => PainelViewModel(servico: getIt<AnaliseService>()),
    )
    ..registerFactoryParam<LimitesViewModel, DateTime?, void>(
      (final competencia, _) => LimitesViewModel(
        servico: getIt<OrcamentoService>(),
        competencia: competencia,
      ),
    );
}
