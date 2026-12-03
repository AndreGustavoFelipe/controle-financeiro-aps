import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late RecorrenciaService servico;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final conta = criarConta(db);
    servico = criarRecorrencias(db, conta.sessao);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    final lazer = await categoria(db, ana, 'Lazer', TipoLancamento.despesa);
    await servico.cadastrar(
      tipo: TipoLancamento.despesa,
      categoriaId: lazer.id,
      descricao: 'Streaming',
      valor: Decimal.parse('39.90'),
      periodicidade: Periodicidade.mensal,
      dataInicio: DateTime(2026, 10, 1),
    );
  });
  tearDown(() => db.close());

  test('encerrar marca a recorrência e relê a lista', () async {
    final vm = RecorrenciasViewModel(servico: servico);
    await vm.ler();
    final item = vm.recorrencias.single;
    expect(item.recorrencia.ativa, isTrue);
    expect(item.categoria.nome, 'Lazer');

    await vm.encerrar.execute(item.recorrencia.id);

    expect(vm.encerrar.result, isA<Ok<void>>());
    expect(vm.recorrencias.single.recorrencia.ativa, isFalse);
  });

  test('separa as ativas das encerradas', () async {
    final vm = RecorrenciasViewModel(servico: servico);
    await vm.ler();
    expect(vm.ativas.map((final i) => i.recorrencia.descricao), ['Streaming']);
    expect(vm.encerradas, isEmpty);

    await vm.encerrar.execute(vm.ativas.single.recorrencia.id);

    expect(vm.ativas, isEmpty);
    expect(vm.encerradas.map((final i) => i.recorrencia.descricao), [
      'Streaming',
    ]);
  });

  test('recorrência inexistente vira erro', () async {
    final vm = RecorrenciasViewModel(servico: servico);
    await vm.ler();

    await vm.encerrar.execute(999);

    expect(vm.encerrar.result, isA<Error<void>>());
  });
}
