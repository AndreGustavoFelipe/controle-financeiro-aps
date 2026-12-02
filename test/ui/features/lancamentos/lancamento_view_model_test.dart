import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view_model.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late Conta conta;
  late int ana;
  late Categoria alimentacao;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
  });
  tearDown(() => db.close());

  Future<LancamentoViewModel> criarVm() async {
    final vm = LancamentoViewModel(
      servico: criarLancamentos(db, conta.sessao),
      agora: () => agoraFixo,
    );
    await vm.ler();
    return vm;
  }

  test('abre em despesa, na data de hoje, com as categorias do tipo', () async {
    final vm = await criarVm();

    expect(vm.pronto, isTrue);
    expect(vm.tipo, TipoLancamento.despesa);
    expect(vm.data, DateTime(2026, 12, 1));
    expect(
      vm.categoriasDoTipo.every((final c) => c.tipo == TipoLancamento.despesa),
      isTrue,
    );
  });

  test('as marcas dos vazios só acendem depois da tentativa', () async {
    final vm = await criarVm();
    expect(vm.pendenciaDe(CampoLancamento.valor), isNull);
    expect(vm.pendenciaDe(CampoLancamento.categoria), isNull);
    expect(vm.bloqueioDe(AcaoLancamento.salvar), isNotNull);

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoLancamento.valor)?.mensagem, 'Informe o valor');
    expect(
      vm.pendenciaDe(CampoLancamento.categoria)?.mensagem,
      'Escolha a categoria',
    );
    expect(await db.select(db.lancamentos).get(), isEmpty);
  });

  test('casas demais, valor acima do máximo e descrição longa bloqueiam '
      'na hora', () async {
    final vm = await criarVm()
      ..alterarValor(Decimal.parse('1.234'), vazio: false)
      ..alterarDescricao('a' * 141);
    expect(vm.pendenciaDe(CampoLancamento.valor)?.bloqueia, isTrue);
    expect(
      vm.pendenciaDe(CampoLancamento.descricao)?.mensagem,
      'Descrição longa demais',
    );

    vm
      ..alterarValor(Decimal.parse('10000000000'), vazio: false)
      ..alterarDescricao('a' * 140);
    expect(
      vm.pendenciaDe(CampoLancamento.valor)?.mensagem,
      'Valor acima do máximo',
    );
    expect(vm.pendenciaDe(CampoLancamento.descricao), isNull);
  });

  test('o texto do campo: casas demais, inválido e apagado', () async {
    final vm = await criarVm()
      ..alterarValor(lerDecimal('10,555'), vazio: false);
    expect(
      vm.pendenciaDe(CampoLancamento.valor)?.mensagem,
      'Use no máximo 2 casas decimais',
    );

    vm.alterarValor(lerDecimal('10.5'), vazio: false);
    expect(vm.pendenciaDe(CampoLancamento.valor)?.mensagem, 'Valor inválido');
    expect(vm.bloqueioDe(AcaoLancamento.salvar)?.campo, CampoLancamento.valor);

    vm.alterarValor(lerDecimal(''), vazio: true);
    expect(vm.pendenciaDe(CampoLancamento.valor), isNull);
  });

  test('a troca de tipo limpa a categoria', () async {
    final vm = await criarVm()
      ..alterarCategoria(alimentacao.id);
    expect(vm.categoriaId, alimentacao.id);

    vm.alterarTipo(TipoLancamento.receita);

    expect(vm.categoriaId, isNull);
    expect(
      vm.categoriasDoTipo.every((final c) => c.tipo == TipoLancamento.receita),
      isTrue,
    );
  });

  test('sem categoria ativa no tipo bloqueia na hora', () async {
    final receitas = await db.categoriaDao.listar(
      ana,
      tipo: TipoLancamento.receita,
    );
    for (final c in receitas) {
      await desativar(db, c.id);
    }
    final vm = await criarVm()
      ..alterarTipo(TipoLancamento.receita);

    final pendencia = vm.pendenciaDe(CampoLancamento.categoria);
    expect(pendencia?.bloqueia, isTrue);
    expect(pendencia?.mensagem, 'Nenhuma categoria ativa neste tipo');
  });

  test('salvar grava o lançamento', () async {
    final vm = await criarVm()
      ..alterarValor(Decimal.parse('42.5'), vazio: false)
      ..alterarCategoria(alimentacao.id)
      ..alterarData(DateTime(2026, 12, 20, 9))
      ..alterarDescricao('Feira');

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    final gravado = (await db.select(db.lancamentos).get()).single;
    expect(gravado.valor, Decimal.parse('42.5'));
    expect(gravado.categoriaId, alimentacao.id);
    expect(gravado.dataLancamento, DateTime(2026, 12, 20));
    expect(gravado.descricao, 'Feira');
    expect(vm.mensagemDeSucesso, 'Lançamento registrado.');
  });

  test('o alerta gerado vai na mensagem do lançamento', () async {
    await criarOrcamento(db, conta.sessao).definirLimites(DateTime(2026, 12), {
      alimentacao.id: Decimal.parse('100'),
    });
    final vm = await criarVm()
      ..alterarValor(Decimal.parse('80'), vazio: false)
      ..alterarCategoria(alimentacao.id);

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    expect(
      vm.mensagemDeSucesso,
      'Lançamento registrado. Alimentação atingiu 80% do limite. '
      'O total do mês atingiu 80% do limite.',
    );
  });

  test('a falha volta com a frase e os dados continuam', () async {
    final vm = await criarVm()
      ..alterarValor(Decimal.parse('10'), vazio: false)
      ..alterarCategoria(alimentacao.id);
    await desativar(db, alimentacao.id);

    await vm.salvar.execute();

    final resultado = vm.salvar.result;
    expect(resultado, isA<Error<bool>>());
    expect(
      mensagemDeErro((resultado! as Error<bool>).error),
      'Esta categoria está desativada',
    );
    expect(vm.categoriaId, alimentacao.id);
    expect(vm.bloqueioDe(AcaoLancamento.salvar), isNull);
  });

  group('edição', () {
    Future<int> registrar() async =>
        (await criarLancamentos(db, conta.sessao).registrar(
          tipo: TipoLancamento.despesa,
          categoriaId: alimentacao.id,
          valor: Decimal.parse('42.5'),
          data: DateTime(2026, 11, 20),
          descricao: 'Feira',
        )).id;

    Future<LancamentoViewModel> editar(final int id) async {
      final vm = LancamentoViewModel(
        servico: criarLancamentos(db, conta.sessao),
        id: id,
        agora: () => agoraFixo,
      );
      await vm.ler();
      return vm;
    }

    test('carrega o lançamento e grava a alteração', () async {
      final id = await registrar();
      final vm = await editar(id);

      expect(vm.editando, isTrue);
      expect(vm.tipo, TipoLancamento.despesa);
      expect(vm.valor, Decimal.parse('42.5'));
      expect(vm.data, DateTime(2026, 11, 20));
      expect(vm.categoriaId, alimentacao.id);
      expect(vm.descricao, 'Feira');
      expect(vm.bloqueioDe(AcaoLancamento.salvar), isNull);

      vm
        ..alterarValor(Decimal.parse('50'), vazio: false)
        ..alterarDescricao('');
      await vm.salvar.execute();

      expect((vm.salvar.result! as Ok<bool>).value, isTrue);
      expect(vm.mensagemDeSucesso, 'Lançamento atualizado.');
      final gravado = (await db.select(db.lancamentos).get()).single;
      expect(gravado.valor, Decimal.parse('50'));
      expect(gravado.descricao, isNull);
    });

    test('a categoria atual aparece mesmo desativada', () async {
      final id = await registrar();
      await desativar(db, alimentacao.id);

      final vm = await editar(id);

      expect(
        vm.categoriasDoTipo.map((final c) => c.id),
        contains(alimentacao.id),
      );
      await vm.salvar.execute();
      expect((vm.salvar.result! as Ok<bool>).value, isTrue);

      vm.alterarTipo(TipoLancamento.receita);
      expect(
        vm.categoriasDoTipo.map((final c) => c.id),
        isNot(contains(alimentacao.id)),
      );
    });

    test('excluir apaga o lançamento', () async {
      final id = await registrar();
      final vm = await editar(id);

      await vm.excluir.execute();

      expect(vm.excluir.completed, isTrue);
      expect(await db.select(db.lancamentos).get(), isEmpty);
    });

    test('o lançamento que não existe vira erro de leitura', () async {
      final vm = await editar(999);

      expect(vm.pronto, isFalse);
      expect(vm.erroLeitura, 'Lançamento não encontrado');
    });
  });

  test('o histórico relê depois do registro', () async {
    final historico = LancamentosViewModel(
      servico: criarLancamentos(db, conta.sessao),
    );
    await historico.ler();
    expect(historico.pronto, isTrue);
    expect(historico.itens, isEmpty);

    final vm = await criarVm()
      ..alterarValor(Decimal.parse('15'), vazio: false)
      ..alterarCategoria(alimentacao.id);
    await vm.salvar.execute();
    await historico.ler();

    expect(historico.itens.single.categoria.nome, 'Alimentação');
    expect(historico.itens.single.lancamento.valor, Decimal.parse('15'));
  });
}
