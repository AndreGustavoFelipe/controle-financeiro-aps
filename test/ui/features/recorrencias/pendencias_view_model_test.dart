import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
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
  late RecorrenciaService servico;
  late Categoria alimentacao;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    servico = criarRecorrencias(db, conta.sessao);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
  });
  tearDown(() => db.close());

  Future<void> cadastrar({final DateTime? inicio}) => servico.cadastrar(
    tipo: TipoLancamento.despesa,
    categoriaId: alimentacao.id,
    descricao: 'Mercado do mês',
    valor: Decimal.fromInt(400),
    periodicidade: Periodicidade.mensal,
    dataInicio: inicio ?? DateTime(2026, 11, 5),
  );

  Future<PendenciasViewModel> criarVm() async {
    final vm = PendenciasViewModel(servico: servico);
    await vm.ler();
    return vm;
  }

  test('sem recorrência, a lista vem vazia e pronta', () async {
    final vm = await criarVm();
    expect(vm.pronto, isTrue);
    expect(vm.erroLeitura, isNull);
    expect(vm.pendentes, isEmpty);
  });

  test('escolher preenche com o valor e a data previstos', () async {
    await cadastrar();
    final vm = await criarVm();
    expect(vm.pendentes, hasLength(1));

    vm.escolher(vm.pendentes.single);

    expect(vm.valor, Decimal.fromInt(400));
    expect(vm.data, DateTime(2026, 11, 5));
    expect(vm.bloqueioDe(AcaoOcorrencia.confirmar), isNull);
  });

  test('confirmar com o valor ajustado grava e tira da lista', () async {
    await cadastrar();
    final vm = await criarVm();
    vm
      ..escolher(vm.pendentes.single)
      ..alterarValor(Decimal.parse('412.30'), vazio: false)
      ..alterarData(DateTime(2026, 11, 7));

    await vm.confirmar.execute();

    expect((vm.confirmar.result! as Ok<bool>).value, isTrue);
    expect(vm.mensagemDeSucesso, 'Ocorrência confirmada.');
    expect(vm.pendentes, isEmpty);
    final lancamento = (await db.select(db.lancamentos).get()).single;
    expect(lancamento.valor, Decimal.parse('412.30'));
    expect(lancamento.dataLancamento, DateTime(2026, 11, 7));
    expect(lancamento.descricao, 'Mercado do mês');
  });

  test('valor apagado bloqueia a confirmação depois da tentativa', () async {
    await cadastrar();
    final vm = await criarVm();
    vm
      ..escolher(vm.pendentes.single)
      ..alterarValor(null, vazio: true);
    expect(vm.pendenciaDe(CampoOcorrencia.valor), isNull);

    await vm.confirmar.execute();

    expect((vm.confirmar.result! as Ok<bool>).value, isFalse);
    expect(
      vm.pendenciaDe(CampoOcorrencia.valor)?.mensagem,
      'Informe o valor',
    );
    expect(await db.select(db.lancamentos).get(), isEmpty);
  });

  test('ignorar marca sem lançamento e tira da lista', () async {
    await cadastrar();
    final vm = await criarVm();
    vm.escolher(vm.pendentes.single);

    await vm.ignorar.execute();

    expect(vm.ignorar.result, isA<Ok<void>>());
    expect(vm.pendentes, isEmpty);
    expect(await db.select(db.lancamentos).get(), isEmpty);
    expect(
      (await db.select(db.ocorrenciasRecorrencia).get()).single.status,
      StatusOcorrencia.ignorada,
    );
  });
}
