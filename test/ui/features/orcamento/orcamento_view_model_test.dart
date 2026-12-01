import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late OrcamentoService servico;
  late LancamentoService lancamentos;
  late Categoria alimentacao;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final conta = criarConta(db);
    servico = criarOrcamento(db, conta.sessao);
    lancamentos = criarLancamentos(db, conta.sessao, orcamento: servico);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
  });
  tearDown(() => db.close());

  Future<OrcamentoViewModel> criarVm() async {
    final vm = OrcamentoViewModel(servico: servico, agora: () => agoraFixo);
    await vm.ler();
    return vm;
  }

  test('abre no mês de hoje, sem limites', () async {
    final vm = await criarVm();

    expect(vm.pronto, isTrue);
    expect(vm.competencia, DateTime(2026, 12));
    expect(vm.categorias, isEmpty);
    expect(vm.alertas, isEmpty);
  });

  test('a troca de mês relê', () async {
    await servico.definirLimites(DateTime(2026, 11), {
      alimentacao.id: Decimal.parse('300'),
    });
    final vm = await criarVm();
    expect(vm.categorias, isEmpty);

    final leitura = vm.mesAnterior();
    expect(vm.competencia, DateTime(2026, 11));
    expect(vm.pronto, isFalse);
    await leitura;

    expect(vm.pronto, isTrue);
    expect(vm.categorias.single.nome, 'Alimentação');
    expect(vm.total?.limite, Decimal.parse('300'));

    await vm.proximoMes();
    await vm.proximoMes();
    expect(vm.competencia, DateTime(2027));
    expect(vm.categorias, isEmpty);
  });

  test('ao reler, mostra o consumo e os alertas do mês', () async {
    final vm = await criarVm();
    await servico.definirLimites(DateTime(2026, 12), {
      alimentacao.id: Decimal.parse('100'),
    });
    await lancamentos.registrar(
      tipo: TipoLancamento.despesa,
      categoriaId: alimentacao.id,
      valor: Decimal.parse('100'),
      data: DateTime(2026, 12, 3),
    );

    await vm.ler();

    final consumo = vm.categorias.single.consumo;
    expect(consumo.percentual, Decimal.parse('100'));
    expect(consumo.faixa, FaixaAlerta.cem);
    expect(
      vm.alertas.map(textoDoAlerta),
      unorderedEquals([
        'Alimentação atingiu 80% do limite',
        'Alimentação atingiu o limite',
        'O total do mês atingiu 80% do limite',
        'O total do mês atingiu o limite',
      ]),
    );
  });
}
