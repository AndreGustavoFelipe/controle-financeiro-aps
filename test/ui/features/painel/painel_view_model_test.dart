import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

Decimal _d(final String valor) => Decimal.parse(valor);

void main() {
  late AppDatabase db;
  late AnaliseService servico;
  late LancamentoService lancamentos;
  late Categoria alimentacao;
  late Categoria salario;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final conta = criarConta(db);
    servico = criarAnalise(db, conta.sessao);
    lancamentos = criarLancamentos(db, conta.sessao);
    final ana = await cadastrarUsuario(conta, 'ana@exemplo.com');
    alimentacao = await categoria(
      db,
      ana,
      'Alimentação',
      TipoLancamento.despesa,
    );
    salario = await categoria(db, ana, 'Salário', TipoLancamento.receita);
  });
  tearDown(() => db.close());

  Future<PainelViewModel> criarVm() async {
    final vm = PainelViewModel(servico: servico, agora: () => agoraFixo);
    await vm.ler();
    return vm;
  }

  test('abre no mês de hoje, sem lançamentos', () async {
    final vm = await criarVm();

    expect(vm.pronto, isTrue);
    expect(vm.mesPronto, isTrue);
    expect(vm.competencia, DateTime(2026, 12));
    expect(vm.saldo, Decimal.zero);
    expect(vm.semLancamentos, isTrue);
    expect(vm.alertas, 0);
  });

  test('a troca de mês relê, e o saldo não muda com o mês', () async {
    await lancamentos.registrar(
      tipo: TipoLancamento.receita,
      categoriaId: salario.id,
      valor: _d('1000'),
      data: DateTime(2026, 11, 5),
    );
    await lancamentos.registrar(
      tipo: TipoLancamento.despesa,
      categoriaId: alimentacao.id,
      valor: _d('300'),
      data: DateTime(2026, 12, 1),
    );
    final vm = await criarVm();
    expect(vm.saldo, _d('700'));
    expect(vm.receitas, Decimal.zero);
    expect(vm.despesas, _d('300'));

    final leitura = vm.mesAnterior();
    expect(vm.competencia, DateTime(2026, 11));
    expect(vm.mesPronto, isFalse);
    expect(vm.pronto, isTrue);
    await leitura;

    expect(vm.mesPronto, isTrue);
    expect(vm.receitas, _d('1000'));
    expect(vm.despesas, Decimal.zero);
    expect(vm.saldo, _d('700'));

    await vm.proximoMes();
    await vm.proximoMes();
    expect(vm.competencia, DateTime(2027));
    expect(vm.semLancamentos, isTrue);
    expect(vm.saldo, _d('700'));
  });

  test('ao reler, mostra o que foi lançado', () async {
    final vm = await criarVm();
    await lancamentos.registrar(
      tipo: TipoLancamento.despesa,
      categoriaId: alimentacao.id,
      valor: _d('42.50'),
      data: DateTime(2026, 12, 1),
    );

    await vm.ler();

    expect(vm.semLancamentos, isFalse);
    expect(vm.despesas, _d('42.50'));
    expect(vm.saldo, _d('-42.50'));
    expect(vm.despesasPorCategoria.single.categoria, 'Alimentação');
    expect(vm.despesasPorCategoria.single.percentual, _d('100'));
  });
}
