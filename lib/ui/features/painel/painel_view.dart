import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PainelView extends StatelessWidget {
  const PainelView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<PainelViewModel>(
        create: (_) => getIt<PainelViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  bool _visivel = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A aba continua viva quando escondida (outra aba ou outra tela por cima):
    // ao voltar, relê para contar o que foi lançado enquanto isso.
    final visivel = TickerMode.valuesOf(context).enabled;
    if (visivel && !_visivel) {
      final vm = context.read<PainelViewModel>();
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.ler());
    }
    _visivel = visivel;
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<PainelViewModel>();
    final textos = Theme.of(context).textTheme;
    return TelaBase(
      titulo: 'Painel',
      rodape: BotaoAcao(
        rotulo: 'Ver análise de gastos',
        onPressed: () => context.push<void>(Rotas.analise),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: ListView(
          padding: const EdgeInsets.all(Espacos.medio),
          children: [
            _Saldo(vm.saldo),
            const SizedBox(height: Espacos.medio),
            SeletorDeMes(
              competencia: vm.competencia,
              aoAnterior: vm.mesAnterior,
              aoProximo: vm.proximoMes,
            ),
            if (!vm.mesPronto)
              const Padding(
                padding: EdgeInsets.all(Espacos.grande),
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Carregando',
                  ),
                ),
              )
            else if (vm.semLancamentos)
              Padding(
                padding: const EdgeInsets.all(Espacos.grande),
                child: Text(
                  'Sem lançamentos neste mês',
                  textAlign: TextAlign.center,
                  style: textos.bodyLarge,
                ),
              )
            else ...[
              _Total(
                rotulo: 'Receitas',
                valor: vm.receitas,
                cor: context.cores.receita,
              ),
              _Total(
                rotulo: 'Despesas',
                valor: vm.despesas,
                cor: context.cores.despesa,
              ),
            ],
            if (vm.mesPronto && vm.alertas > 0)
              ListTile(
                leading: Icon(
                  Icons.warning_amber_outlined,
                  color: context.cores.aviso,
                ),
                title: Text(
                  vm.alertas == 1
                      ? '1 alerta neste mês'
                      : '${vm.alertas} alertas neste mês',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(Rotas.orcamento),
              ),
            if (vm.mesPronto && vm.despesasPorCategoria.isNotEmpty)
              _DespesasPorCategoria(vm),
          ],
        ),
      ),
    );
  }
}

class _Saldo extends StatelessWidget {
  const _Saldo(this.saldo);

  final Decimal saldo;

  @override
  Widget build(final BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Espacos.medio),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo atual', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: Espacos.pequeno),
          Text(
            formatarMoeda(saldo),
            style: context.tipografia.valorGrande.copyWith(
              color: saldo < Decimal.zero ? context.cores.despesa : null,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.rotulo, required this.valor, required this.cor});

  final String rotulo;
  final Decimal valor;
  final Color cor;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return ListTile(
      title: Text(rotulo, style: textos.titleMedium),
      trailing: Text(
        formatarMoeda(valor),
        style: textos.titleMedium?.copyWith(color: cor),
      ),
    );
  }
}

class _DespesasPorCategoria extends StatelessWidget {
  const _DespesasPorCategoria(this.vm);

  final PainelViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final paleta = [
      esquema.primary,
      esquema.tertiary,
      context.cores.aviso,
      context.cores.receita,
      esquema.secondary,
      context.cores.despesa,
      esquema.outline,
      esquema.onSurfaceVariant,
    ];
    Color corDe(final int indice) => paleta[indice % paleta.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Espacos.medio),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Espacos.medio),
          Text(
            'Despesas por categoria',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: Espacos.medio),
          // A legenda abaixo diz o mesmo em texto para o leitor de tela.
          ExcludeSemantics(
            child: SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 50,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: [
                    for (final (indice, gasto)
                        in vm.despesasPorCategoria.indexed)
                      PieChartSectionData(
                        value: gasto.valor.toDouble(),
                        color: corDe(indice),
                        radius: 36,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Espacos.medio),
          for (final (indice, gasto) in vm.despesasPorCategoria.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espacos.minimo),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: corDe(indice),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Espacos.pequeno),
                  Expanded(child: Text(gasto.categoria)),
                  const SizedBox(width: Espacos.pequeno),
                  Text(
                    '${formatarMoeda(gasto.valor)} · '
                    '${formatarPercentual(gasto.percentual)}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
