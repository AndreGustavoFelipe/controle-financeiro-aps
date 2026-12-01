import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/ui/features/conta/entrar_view_model.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    await conta.conta.cadastrar(
      nome: 'Ana',
      email: 'ana@exemplo.com',
      senha: 'segredo',
      aceitouTermo: true,
    );
    await conta.sessao.encerrar();
  });
  tearDown(() => db.close());

  test('vazios só marcam depois da tentativa e não consultam', () async {
    final vm = EntrarViewModel(servico: conta.conta);
    expect(vm.pendenciaDe(CampoEntrar.email), isNull);

    await vm.entrar.execute();

    expect((vm.entrar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoEntrar.email), isNotNull);
    expect(vm.pendenciaDe(CampoEntrar.senha), isNotNull);
  });

  test('e-mail e senha certos entram', () async {
    final vm = EntrarViewModel(servico: conta.conta)
      ..alterarEmail('Ana@Exemplo.com ')
      ..alterarSenha('segredo');

    await vm.entrar.execute();

    expect((vm.entrar.result! as Ok<bool>).value, isTrue);
    expect(conta.sessao.autenticado, isTrue);
  });

  test('senha errada volta como falha com a frase', () async {
    final vm = EntrarViewModel(servico: conta.conta)
      ..alterarEmail('ana@exemplo.com')
      ..alterarSenha('errada');

    await vm.entrar.execute();

    final resultado = vm.entrar.result;
    expect(resultado, isA<Error<bool>>());
    expect(
      mensagemDeErro((resultado! as Error<bool>).error),
      'E-mail ou senha incorretos',
    );
    expect(conta.sessao.autenticado, isFalse);
  });
}
