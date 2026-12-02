import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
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
  });
  tearDown(() => db.close());

  MaisViewModel criarVm() => MaisViewModel(
    servico: conta.conta,
    recorrencias: criarRecorrencias(db, conta.sessao),
  );

  test('sair encerra a sessão', () async {
    final vm = criarVm();

    await vm.sair.execute();

    expect(vm.sair.result, isA<Ok<void>>());
    expect(conta.sessao.autenticado, isFalse);
    expect(await conta.cofre.lerUsuarioDaSessao(), isNull);
  });

  test('conta as pendências na abertura', () async {
    final vm = criarVm();
    await vm.ler();
    expect(vm.pendencias, 0);

    final moradia = await categoria(
      db,
      conta.sessao.usuarioId,
      'Moradia',
      TipoLancamento.despesa,
    );
    await criarRecorrencias(db, conta.sessao).cadastrar(
      tipo: TipoLancamento.despesa,
      categoriaId: moradia.id,
      descricao: 'Aluguel',
      valor: Decimal.fromInt(1200),
      periodicidade: Periodicidade.mensal,
      dataInicio: DateTime(2026, 9, 1),
    );
    await vm.ler();

    expect(vm.erroLeitura, isNull);
    expect(vm.pendencias, 4);
  });
}
