part of '../dependencies.dart';

void _registrarPlatform() {
  getIt.registerLazySingleton<CofreSeguro>(
    () => CofreSeguro(const FlutterSecureStorage()),
  );
}
