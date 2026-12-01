import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:get_it/get_it.dart';

part 'dependencies/local.dart';
part 'dependencies/platform.dart';
part 'dependencies/services.dart';
part 'dependencies/view_models.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  _registrarLocal();
  _registrarPlatform();
  _registrarServices();
  _registrarViewModels();
}
