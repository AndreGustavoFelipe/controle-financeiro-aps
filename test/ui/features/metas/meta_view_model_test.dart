import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late MetaService servico;
  late int metaId;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final conta = criarConta(db);
    servico = MetaService(dao: db.metaDao, sessao: conta.sessao);
    await cadastrarUsuario(conta, 'ana@exemplo.com');
    metaId = await servico.criar(
      titulo: 'Reformar a cozinha',
      valorAlvo: Decimal.fromInt(200),
    );
  });
  tearDown(() => db.close());

  Future<MetaViewModel> criarVm({final int? id}) async {
    final vm = MetaViewModel(
      servico: servico,
      id: id ?? metaId,
      agora: () => agoraFixo,
    );
    await vm.ler();
    return vm;
  }

  test('a lista mostra o acumulado e o percentual', () async {
    await servico.registrarAporte(
      metaId,
      valor: Decimal.fromInt(50),
      data: agoraFixo,
    );
    final vm = MetasViewModel(servico: servico);
    await vm.ler();
    expect(vm.pronto, isTrue);
    final item = vm.metas.single;
    expect(item.acumulado, Decimal.fromInt(50));
    expect(item.percentual, Decimal.fromInt(25));
  });

  test('abre sem aportes, com tudo a fazer', () async {
    final vm = await criarVm();
    expect(vm.pronto, isTrue);
    expect(vm.meta?.titulo, 'Reformar a cozinha');
    expect(vm.percentual, Decimal.zero);
    expect(vm.falta, Decimal.fromInt(200));
    expect(vm.aportes, isEmpty);
    expect(vm.data, DateTime(2026, 12, 1));
  });

  test('o aporte grava com a data de hoje e relê o progresso', () async {
    final vm = await criarVm();
    vm
      ..novoAporte()
      ..alterarValor(Decimal.fromInt(150), vazio: false);

    await vm.registrarAporte.execute();

    expect((vm.registrarAporte.result! as Ok<bool>).value, isTrue);
    expect(vm.percentual, Decimal.fromInt(75));
    expect(vm.acumulado, Decimal.fromInt(150));
    expect(vm.falta, Decimal.fromInt(50));
    expect(vm.aportes.single.dataAporte, DateTime(2026, 12, 1));

    vm.alterarValor(Decimal.fromInt(90), vazio: false);
    await vm.registrarAporte.execute();

    expect(vm.percentual, Decimal.fromInt(120));
    expect(vm.falta, Decimal.zero);
  });

  test('valor vazio só acende no toque e nada grava', () async {
    final vm = await criarVm();
    vm.novoAporte();
    expect(vm.pendenciaDe(CampoAporte.valor), isNull);
    expect(vm.bloqueioDe(AcaoAporte.registrar), isNotNull);

    await vm.registrarAporte.execute();

    expect((vm.registrarAporte.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoAporte.valor)?.mensagem, 'Informe o valor');
    expect((await servico.detalhe(metaId)).aportes, isEmpty);

    vm.novoAporte();
    expect(vm.pendenciaDe(CampoAporte.valor), isNull);
  });

  test('valor zero e texto inválido marcam o campo', () async {
    final vm = await criarVm();
    vm.alterarValor(null, vazio: false);
    expect(vm.pendenciaDe(CampoAporte.valor)?.mensagem, 'Valor inválido');

    vm.alterarValor(Decimal.zero, vazio: false);
    await vm.registrarAporte.execute();
    expect(
      vm.pendenciaDe(CampoAporte.valor)?.mensagem,
      'Informe um valor maior que zero',
    );
  });

  test('meta inexistente vira erro de leitura', () async {
    final vm = await criarVm(id: 999);
    expect(vm.pronto, isFalse);
    expect(vm.erroLeitura, 'Meta não encontrada');
  });
}
