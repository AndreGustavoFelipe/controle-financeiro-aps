import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/platform/cofre_seguro.dart';
import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final agoraFixo = DateTime(2026, 12, 1, 14, 30);

typedef Conta = ({ContaService conta, SessaoService sessao, CofreSeguro cofre});

Conta criarConta(final AppDatabase db) {
  final cofre = CofreSeguro(const FlutterSecureStorage());
  final sessao = SessaoService(cofre: cofre);
  return (
    conta: ContaService(
      db: db,
      usuarios: db.usuarioDao,
      categorias: db.categoriaDao,
      sessao: sessao,
      gerarSal: () => 'a1b2c3',
      agora: () => agoraFixo,
    ),
    sessao: sessao,
    cofre: cofre,
  );
}
