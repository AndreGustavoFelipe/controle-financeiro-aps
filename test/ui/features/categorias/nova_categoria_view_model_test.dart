import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view_model.dart';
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

  Future<NovaCategoriaViewModel> criarVm({final TipoLancamento? tipo}) async {
    final vm = NovaCategoriaViewModel(servico: servico, tipo: tipo);
    await vm.ler();
    return vm;
  }

  test('começa no tipo da lista de origem', () async {
    final vm = await criarVm(tipo: TipoLancamento.receita);
    expect(vm.tipo, TipoLancamento.receita);
    expect((await criarVm()).tipo, TipoLancamento.despesa);
  });

  test('nome vazio só acende depois da tentativa', () async {
    final vm = await criarVm();
    expect(vm.pendenciaDe(CampoNovaCategoria.nome), isNull);
    expect(vm.bloqueioDe(AcaoNovaCategoria.salvar), isNotNull);

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoNovaCategoria.nome)?.mensagem, 'Informe o nome');
  });

  test('nome repetido no tipo aparece na hora, ignorando maiúsculas', () async {
    final vm = await criarVm()
      ..alterarNome('alimentação ');

    final pendencia = vm.pendenciaDe(CampoNovaCategoria.nome);
    expect(pendencia?.mensagem, 'Já existe com esse nome');
    expect(pendencia?.bloqueia, isTrue);

    vm.alterarTipo(TipoLancamento.receita);
    expect(vm.pendenciaDe(CampoNovaCategoria.nome), isNull);
  });

  test('nome com mais de 60 caracteres bloqueia', () async {
    final vm = await criarVm()
      ..alterarNome('a' * 61);

    expect(
      vm.pendenciaDe(CampoNovaCategoria.nome)?.mensagem,
      'Nome longo demais',
    );
  });

  test('salvar grava a categoria no tipo escolhido', () async {
    final vm = await criarVm()
      ..alterarTipo(TipoLancamento.receita)
      ..alterarNome(' Aluguel recebido ');

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    final criada = await categoria(
      db,
      ana,
      'Aluguel recebido',
      TipoLancamento.receita,
    );
    expect(criada.ativa, isTrue);
  });
}
