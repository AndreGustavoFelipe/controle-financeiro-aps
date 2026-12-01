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
    );
}
