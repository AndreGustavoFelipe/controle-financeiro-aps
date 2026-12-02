import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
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
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    salario = await categoria(db, ana, 'Salário', TipoLancamento.receita);
  });
  tearDown(() => db.close());

  Future<NovaRecorrenciaViewModel> criarVm() async {
    final vm = NovaRecorrenciaViewModel(
      servico: criarRecorrencias(db, conta.sessao),
      agora: () => agoraFixo,
    );
    await vm.ler();
    return vm;
  }

  test('abre em despesa, mensal e com início hoje', () async {
    final vm = await criarVm();
    expect(vm.tipo, TipoLancamento.despesa);
    expect(vm.periodicidade, Periodicidade.mensal);
    expect(vm.dataInicio, DateTime(2026, 12, 1));
  });

  test('vazios só marcam depois da tentativa; descrição longa bloqueia '
      'na hora', () async {
    final vm = await criarVm();
    expect(vm.pendenciaDe(CampoRecorrencia.descricao), isNull);

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isFalse);
    expect(
      vm.pendenciaDe(CampoRecorrencia.descricao)?.mensagem,
      'Informe a descrição',
    );
    expect(vm.pendenciaDe(CampoRecorrencia.valor)?.mensagem, 'Informe o valor');
    expect(
      vm.pendenciaDe(CampoRecorrencia.categoria)?.mensagem,
      'Escolha a categoria',
    );

    final nova = await criarVm()
      ..alterarDescricao('a' * 141);
    expect(
      nova.pendenciaDe(CampoRecorrencia.descricao)?.mensagem,
      'Descrição longa demais',
    );
    expect(await db.select(db.recorrencias).get(), isEmpty);
  });

  test('salvar grava a recorrência escolhida', () async {
    final vm = await criarVm()
      ..alterarTipo(TipoLancamento.receita)
      ..alterarCategoria(salario.id)
      ..alterarDescricao(' Salário da empresa ')
      ..alterarValor(Decimal.fromInt(5000), vazio: false)
      ..alterarPeriodicidade(Periodicidade.anual)
      ..alterarDataInicio(DateTime(2026, 1, 5));

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    final gravada = (await db.select(db.recorrencias).get()).single;
    expect(gravada.descricao, 'Salário da empresa');
    expect(gravada.valor, Decimal.fromInt(5000));
    expect(gravada.periodicidade, Periodicidade.anual);
    expect(gravada.dataInicio, DateTime(2026, 1, 5));
    expect(gravada.categoriaId, salario.id);
  });
}
