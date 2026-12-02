import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/data/services/falha_da_categoria.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apoio/conta.dart';
import '../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;
  late CategoriaService servico;
  late int ana;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = CategoriaService(dao: db.categoriaDao, sessao: conta.sessao);
    ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
  });
  tearDown(() => db.close());

  Matcher falhaCom(final String mensagem) => throwsA(
    isA<FalhaDaCategoria>().having(mensagemDeErro, 'mensagem', mensagem),
  );

  Future<List<String>> nomes(final TipoLancamento tipo) async => [
    for (final c in await servico.listar(tipo: tipo)) c.nome,
  ];

  test('cria a categoria do usuário, sem os espaços das pontas', () async {
    final id = await servico.criar(
      nome: '  Pets ',
      tipo: TipoLancamento.despesa,
    );

    final criada = await db.categoriaDao.porId(id, ana);
    expect(criada?.nome, 'Pets');
    expect(criada?.tipo, TipoLancamento.despesa);
    expect(criada?.ativa, isTrue);
  });

  test('nome repetido no tipo falha, ignorando maiúsculas', () async {
    await expectLater(
      servico.criar(nome: 'Alimentação', tipo: TipoLancamento.despesa),
      falhaCom('Já existe uma categoria com esse nome'),
    );
    await expectLater(
      servico.criar(nome: ' alimentação ', tipo: TipoLancamento.despesa),
      falhaCom('Já existe uma categoria com esse nome'),
    );
    expect(await nomes(TipoLancamento.despesa), hasLength(9));
  });

  test('o mesmo nome pode existir em tipos diferentes', () async {
    await servico.criar(nome: 'Alimentação', tipo: TipoLancamento.receita);

    expect(await nomes(TipoLancamento.receita), contains('Alimentação'));
    expect(await nomes(TipoLancamento.despesa), contains('Alimentação'));
  });

  test('nome vazio falha', () async {
    await expectLater(
      servico.criar(nome: '   ', tipo: TipoLancamento.despesa),
      falhaCom('Informe o nome'),
    );
  });

  test('desativar mantém a categoria e desativar de novo não é erro', () async {
    final lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);

    await servico.desativar(lazer.id);
    await servico.desativar(lazer.id);

    expect((await db.categoriaDao.porId(lazer.id, ana))?.ativa, isFalse);
    expect(await nomes(TipoLancamento.despesa), contains('Lazer'));
  });

  test('listar só ativas deixa a desativada de fora', () async {
    final lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);
    await servico.desativar(lazer.id);

    final ativas = await servico.listar(
      tipo: TipoLancamento.despesa,
      apenasAtivas: true,
    );

    expect(ativas.map((final c) => c.nome), isNot(contains('Lazer')));
    expect(ativas, hasLength(8));
  });

  test('lista por nome', () async {
    expect(await nomes(TipoLancamento.receita), [
      'Outras receitas',
      'Renda extra',
      'Rendimentos',
      'Salário',
    ]);
  });

  test('o usuário não vê nem desativa a categoria de outro', () async {
    await servico.criar(nome: 'Pets', tipo: TipoLancamento.despesa);
    final pets = await categoria(db, ana, 'Pets', TipoLancamento.despesa);
    await conta.conta.sair();
    await cadastrarUsuario(conta, 'bia@exemplo.com');

    expect(await nomes(TipoLancamento.despesa), isNot(contains('Pets')));
    await expectLater(
      servico.desativar(pets.id),
      falhaCom('Categoria não encontrada'),
    );
    expect((await db.categoriaDao.porId(pets.id, ana))?.ativa, isTrue);
  });
}
