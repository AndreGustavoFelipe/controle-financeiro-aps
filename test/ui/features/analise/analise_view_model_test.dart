import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  late AppDatabase db;
  late Conta conta;
  late LancamentoService lancamentos;
  late Categoria alimentacao;
  late Categoria transporte;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    conta = criarConta(db);
    lancamentos = criarLancamentos(db, conta.sessao);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    transporte = await categoria(db, ana, 'Transporte', TipoLancamento.despesa);
  });
  tearDown(() => db.close());

  Future<void> gasto(
    final Categoria categoria,
    final String valor,
    final DateTime data,
  ) => lancamentos.registrar(
    tipo: TipoLancamento.despesa,
    categoriaId: categoria.id,
    valor: _d(valor),
    data: data,
  );

  Future<AnaliseViewModel> criarVm() async {
    final vm = AnaliseViewModel(
      servico: criarAnalise(db, conta.sessao),
      agora: () => agoraFixo,
    );
    await vm.ler();
    return vm;
  }

  test('abre no mês de hoje, sem nada para comparar', () async {
    final vm = await criarVm();

    expect(vm.pronto, isTrue);
    expect(vm.competencia, DateTime(2026, 12));
    expect(vm.comparacao, isEmpty);
    expect(vm.evolucao, hasLength(6));
    expect(vm.evolucaoVazia, isTrue);
  });

  test('os textos da variação, inclusive sem base', () async {
    await gasto(alimentacao, '125', DateTime(2026, 12, 1));
    await gasto(alimentacao, '100', DateTime(2026, 11, 1));
    await gasto(transporte, '80', DateTime(2026, 12, 1));
    final vm = await criarVm();

    final textos = {
      for (final item in vm.comparacao)
        item.categoria: vm.textoDaVariacao(item),
    };

    expect(textos, {
      'Alimentação': '+25,0%',
      'Transporte': 'Sem base de comparação',
    });
    expect(vm.evolucaoVazia, isFalse);
  });

  test('a queda aparece com o sinal de menos', () async {
    await gasto(alimentacao, '100', DateTime(2026, 11, 1));
    await gasto(alimentacao, '50', DateTime(2026, 12, 1));
    final vm = await criarVm();

    expect(vm.textoDaVariacao(vm.comparacao.single), '-50,0%');
  });

  test('a troca de mês relê a comparação e a evolução', () async {
    await gasto(alimentacao, '40', DateTime(2026, 11, 1));
    await gasto(alimentacao, '100', DateTime(2026, 10, 1));
    final vm = await criarVm();
    expect(vm.comparacao.single.atual, Decimal.zero);
    expect(vm.textoDaVariacao(vm.comparacao.single), '-100,0%');

    final leitura = vm.mesAnterior();
    expect(vm.competencia, DateTime(2026, 11));
    expect(vm.pronto, isFalse);
    await leitura;

    expect(vm.pronto, isTrue);
    expect(vm.comparacao.single.atual, _d('40'));
    expect(vm.textoDaVariacao(vm.comparacao.single), '-60,0%');
    expect(vm.evolucao.last.mes, DateTime(2026, 11));
    expect(vm.evolucao.first.mes, DateTime(2026, 6));

    await vm.proximoMes();
    await vm.proximoMes();
    expect(vm.competencia, DateTime(2027));
    expect(vm.comparacao, isEmpty);
    expect(vm.evolucao.last.mes, DateTime(2027));
  });
}
