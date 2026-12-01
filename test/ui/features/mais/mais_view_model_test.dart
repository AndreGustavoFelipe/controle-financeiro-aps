import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  test('sair encerra a sessão', () async {
    final conta = criarConta(db);
    await conta.conta.cadastrar(
      nome: 'Ana',
      email: 'ana@exemplo.com',
      senha: 'segredo',
      aceitouTermo: true,
    );
    final vm = MaisViewModel(servico: conta.conta);

    await vm.sair.execute();

    expect(vm.sair.result, isA<Ok<void>>());
    expect(conta.sessao.autenticado, isFalse);
    expect(await conta.cofre.lerUsuarioDaSessao(), isNull);
  });
}
