import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/falha_da_conta.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/senha.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apoio/conta.dart';

void main() {
  late AppDatabase db;
  late Conta conta;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
  });
  tearDown(() => db.close());

  Future<void> cadastrarAna({final String email = 'ana@exemplo.com'}) =>
      conta.conta.cadastrar(
        nome: ' Ana ',
        email: email,
        senha: 'segredo',
        aceitouTermo: true,
      );

  Matcher falhaCom(final String mensagem) =>
      isA<FalhaDaConta>().having(mensagemDeErro, 'mensagem', mensagem);

  test('cadastro cria o usuário, as 13 categorias padrão e a sessão', () async {
    await cadastrarAna(email: ' Ana@Exemplo.COM ');

    final usuarios = await db.select(db.usuarios).get();
    expect(usuarios, hasLength(1));
    final ana = usuarios.single;
    expect(ana.nome, 'Ana');
    expect(ana.email, 'ana@exemplo.com');
    expect(ana.consentimentoEm, agoraFixo);
    expect(ana.senhaHash, gerarHashDeSenha('segredo', 'a1b2c3'));

    final categorias = await db.select(db.categorias).get();
    expect(categorias, hasLength(13));
    expect(categorias.every((final c) => c.usuarioId == ana.id), isTrue);
    expect(categorias.every((final c) => c.ativa), isTrue);
    expect(
      categorias.where((final c) => c.tipo == TipoLancamento.despesa),
      hasLength(9),
    );

    expect(conta.sessao.usuarioIdAtual, ana.id);
    expect(await conta.cofre.lerUsuarioDaSessao(), ana.id);
  });

  test('e-mail repetido falha e não grava nada', () async {
    await cadastrarAna();
    await conta.sessao.encerrar();

    await expectLater(
      cadastrarAna(email: 'ANA@exemplo.com'),
      throwsA(falhaCom('Este e-mail já tem uma conta')),
    );
    expect(await db.select(db.usuarios).get(), hasLength(1));
    expect(await db.select(db.categorias).get(), hasLength(13));
    expect(conta.sessao.autenticado, isFalse);
  });

  test('sem aceite do termo falha e não grava', () async {
    await expectLater(
      conta.conta.cadastrar(
        nome: 'Ana',
        email: 'ana@exemplo.com',
        senha: 'segredo',
        aceitouTermo: false,
      ),
      throwsA(falhaCom('Aceite o termo para continuar')),
    );
    expect(await db.select(db.usuarios).get(), isEmpty);
    expect(conta.sessao.autenticado, isFalse);
  });

  test('entrar com e-mail e senha certos inicia a sessão', () async {
    await cadastrarAna();
    await conta.sessao.encerrar();

    await conta.conta.entrar(email: '  ANA@Exemplo.com', senha: 'segredo');

    final ana = await db.usuarioDao.porEmail('ana@exemplo.com');
    expect(conta.sessao.usuarioId, ana!.id);
  });

  test('senha errada ou e-mail desconhecido recusam igual', () async {
    await cadastrarAna();
    await conta.sessao.encerrar();

    await expectLater(
      conta.conta.entrar(email: 'ana@exemplo.com', senha: 'outra'),
      throwsA(falhaCom('E-mail ou senha incorretos')),
    );
    await expectLater(
      conta.conta.entrar(email: 'bia@exemplo.com', senha: 'segredo'),
      throwsA(falhaCom('E-mail ou senha incorretos')),
    );
    expect(conta.sessao.autenticado, isFalse);
  });

  test('sair limpa a sessão e o cofre', () async {
    await cadastrarAna();

    await conta.conta.sair();

    expect(conta.sessao.autenticado, isFalse);
    expect(() => conta.sessao.usuarioId, throwsA(falhaCom('Sessão encerrada')));
    expect(await conta.cofre.lerUsuarioDaSessao(), isNull);
  });

  test('a sessão gravada volta no carregar', () async {
    await cadastrarAna();
    final id = conta.sessao.usuarioId;

    final reaberta = criarConta(db).sessao;
    await reaberta.carregar();

    expect(reaberta.usuarioIdAtual, id);
  });
}
