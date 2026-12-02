import 'package:controle_financeiro/config/environment.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/alerta_dao.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/local/dao/limite_dao.dart';
import 'package:controle_financeiro/data/local/dao/meta_dao.dart';
import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/data/local/dao/usuario_dao.dart';
import 'package:controle_financeiro/data/platform/cofre_seguro.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/data/services/dados_exemplo_service.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view_model.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view_model.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
