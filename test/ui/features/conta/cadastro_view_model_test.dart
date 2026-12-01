import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/ui/features/conta/cadastro_view_model.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
  });
  tearDown(() => db.close());

  CadastroViewModel criarVm() => CadastroViewModel(servico: conta.conta);

  CadastroViewModel preenchida() => criarVm()
    ..alterarNome('Ana')
    ..alterarEmail('ana@exemplo.com')
    ..alterarSenha('segredo')
    ..alterarAceite(true);

  test('as marcas dos vazios só acendem depois da tentativa', () async {
    final vm = criarVm();
    for (final campo in CampoCadastro.values) {
      expect(vm.pendenciaDe(campo), isNull);
    }
    expect(vm.bloqueioDe(AcaoCadastro.cadastrar), isNotNull);

    await vm.cadastrar.execute();

    expect((vm.cadastrar.result! as Ok<bool>).value, isFalse);
    for (final campo in CampoCadastro.values) {
      expect(vm.pendenciaDe(campo), isNotNull, reason: campo.name);
    }
    expect(
      vm.pendenciaDe(CampoCadastro.termo)!.mensagem,
      'Aceite o termo para continuar',
    );
    expect(await db.select(db.usuarios).get(), isEmpty);
  });

  test('e-mail sem formato e nome longo bloqueiam na hora', () {
    final vm = criarVm()
      ..alterarNome('A' * 121)
      ..alterarEmail('ana@exemplo');
    expect(vm.pendenciaDe(CampoCadastro.nome)?.bloqueia, isTrue);
    expect(vm.pendenciaDe(CampoCadastro.email)?.bloqueia, isTrue);

    vm
      ..alterarNome('A' * 120)
      ..alterarEmail('${'a' * 139}@exemplo.com');
    expect(vm.pendenciaDe(CampoCadastro.nome), isNull);
    expect(
      vm.pendenciaDe(CampoCadastro.email)?.mensagem,
      'E-mail longo demais',
    );
  });

  test('sem aceite não grava', () async {
    final vm = preenchida()..alterarAceite(false);

    await vm.cadastrar.execute();

    expect((vm.cadastrar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoCadastro.termo), isNotNull);
    expect(await db.select(db.usuarios).get(), isEmpty);
  });

  test('e-mail repetido volta como falha com a frase', () async {
    await conta.conta.cadastrar(
      nome: 'Outra',
      email: 'ana@exemplo.com',
      senha: 'x',
      aceitouTermo: true,
    );
    await conta.sessao.encerrar();
    final vm = preenchida();

    await vm.cadastrar.execute();

    final resultado = vm.cadastrar.result;
    expect(resultado, isA<Error<bool>>());
    expect(
      mensagemDeErro((resultado! as Error<bool>).error),
      'Este e-mail já tem uma conta',
    );
    expect(conta.sessao.autenticado, isFalse);
  });

  test('sucesso grava e inicia a sessão', () async {
    final vm = preenchida();

    await vm.cadastrar.execute();

    expect((vm.cadastrar.result! as Ok<bool>).value, isTrue);
    final ana = await db.usuarioDao.porEmail('ana@exemplo.com');
    expect(conta.sessao.usuarioIdAtual, ana!.id);
  });
}
