import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view_model.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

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

  Future<CategoriasViewModel> criarVm() async {
    final vm = CategoriasViewModel(servico: servico);
    await vm.ler();
    return vm;
  }

  test('abre em despesas e alterna para receitas', () async {
    final vm = await criarVm();

    expect(vm.pronto, isTrue);
    expect(vm.tipo, TipoLancamento.despesa);
    expect(vm.categoriasDoTipo, hasLength(9));
    expect(vm.categoriasDoTipo.first.nome, 'Alimentação');

    vm.alterarTipo(TipoLancamento.receita);

    expect(
      vm.categoriasDoTipo.map((final c) => c.nome),
      containsAll(['Salário', 'Renda extra']),
    );
  });

  test('desativar chama o service e recarrega a lista', () async {
    final vm = await criarVm();
    final lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);

    await vm.desativar.execute(lazer.id);

    expect(vm.desativar.result, isA<Ok<void>>());
    expect((await db.categoriaDao.porId(lazer.id, ana))?.ativa, isFalse);
    final naTela = vm.categoriasDoTipo.singleWhere(
      (final c) => c.id == lazer.id,
    );
    expect(naTela.ativa, isFalse);
  });

  test('desativar a categoria de outro usuário vira erro', () async {
    final vm = await criarVm();

    await vm.desativar.execute(9999);

    final resultado = vm.desativar.result;
    expect(resultado, isA<Error<void>>());
    expect(
      mensagemDeErro((resultado! as Error<void>).error),
      'Categoria não encontrada',
    );
  });
}
