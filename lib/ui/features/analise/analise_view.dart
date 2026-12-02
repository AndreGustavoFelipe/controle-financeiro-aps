import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/analise/analise_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AnaliseView extends StatelessWidget {
  const AnaliseView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<AnaliseViewModel>(
        create: (_) => getIt<AnaliseViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<AnaliseViewModel>();
    return TelaBase(
      titulo: 'Análise de gastos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacos.pequeno),
            child: SeletorDeMes(
              competencia: vm.competencia,
              aoAnterior: vm.mesAnterior,
              aoProximo: vm.proximoMes,
            ),
          ),
          Expanded(
            child: ConteudoOuErro(
              pronto: vm.pronto,
              erro: vm.erroLeitura,
              aoTentarDeNovo: vm.ler,
              child: ListView(
                padding: const EdgeInsets.all(Espacos.medio),
                children: [
                  _Comparacao(vm),
                  const SizedBox(height: Espacos.grande),
                  _Evolucao(vm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Comparacao extends StatelessWidget {
  const _Comparacao(this.vm);

  final AnaliseViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Comparação com o mês anterior', style: textos.titleMedium),
        const SizedBox(height: Espacos.pequeno),
        if (vm.comparacao.isEmpty)
          Text(
            'Sem despesas neste mês nem no anterior',
            style: textos.bodyLarge,
          )
        else
          for (final item in vm.comparacao) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espacos.pequeno),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.categoria, style: textos.titleSmall),
                      ),
                      const SizedBox(width: Espacos.pequeno),
                      _Variacao(
                        variacao: item.variacao,
                        texto: vm.textoDaVariacao(item),
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacos.minimo),
                  Text('Este mês: ${formatarMoeda(item.atual)}'),
                  Text('Mês anterior: ${formatarMoeda(item.anterior)}'),
                ],
              ),
            ),
            const Divider(height: 1),
          ],
      ],
    );
  }
}

class _Variacao extends StatelessWidget {
  const _Variacao({required this.variacao, required this.texto});

  final Decimal? variacao;
  final String texto;

  @override
  Widget build(final BuildContext context) {
    final neutra = Theme.of(context).colorScheme.onSurfaceVariant;
    final (icone, cor) = switch (variacao) {
      null => (null, neutra),
      final v when v > Decimal.zero => (
        Icons.arrow_upward,
        context.cores.despesa,
      ),
      final v when v < Decimal.zero => (
        Icons.arrow_downward,
        context.cores.receita,
      ),
      _ => (Icons.remove, neutra),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icone != null) Icon(icone, size: 18, color: cor),
        Text(
          texto,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cor),
        ),
      ],
    );
  }
}

class _Evolucao extends StatelessWidget {
  const _Evolucao(this.vm);

  final AnaliseViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Evolução dos últimos 6 meses', style: textos.titleMedium),
        const SizedBox(height: Espacos.pequeno),
        if (vm.evolucaoVazia)
          Text('Sem lançamentos nestes 6 meses', style: textos.bodyLarge)
        else ...[
          // A lista abaixo diz o mesmo em texto para o leitor de tela.
          ExcludeSemantics(child: _GraficoDeBarras(vm)),
          const SizedBox(height: Espacos.pequeno),
          Wrap(
            spacing: Espacos.medio,
            children: [
              _ItemDaLegenda(rotulo: 'Receitas', cor: context.cores.receita),
              _ItemDaLegenda(rotulo: 'Despesas', cor: context.cores.despesa),
            ],
          ),
          const SizedBox(height: Espacos.medio),
          for (final mes in vm.evolucao)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espacos.minimo),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(formatarMes(mes.mes))),
                  const SizedBox(width: Espacos.pequeno),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Receitas ${formatarMoeda(mes.receitas)}',
                        style: textos.bodyMedium?.copyWith(
                          color: context.cores.receita,
                        ),
                      ),
                      Text(
                        'Despesas ${formatarMoeda(mes.despesas)}',
                        style: textos.bodyMedium?.copyWith(
                          color: context.cores.despesa,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _GraficoDeBarras extends StatelessWidget {
  const _GraficoDeBarras(this.vm);

  final AnaliseViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final estiloDoMes = Theme.of(context).textTheme.bodySmall;
    final evolucao = vm.evolucao;
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          barTouchData: const BarTouchData(enabled: false),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: esquema.outlineVariant, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                // O rótulo cresce com a fonte do sistema.
                reservedSize: MediaQuery.textScalerOf(context).scale(28),
                getTitlesWidget: (final valor, final meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    formatarMesCurto(evolucao[valor.toInt()].mes),
                    style: estiloDoMes,
                  ),
                ),
              ),
            ),
          ),
          barGroups: [
            for (final (indice, mes) in evolucao.indexed)
              BarChartGroupData(
                x: indice,
                barRods: [
                  BarChartRodData(
                    toY: mes.receitas.toDouble(),
                    color: context.cores.receita,
                    width: 10,
                  ),
                  BarChartRodData(
                    toY: mes.despesas.toDouble(),
                    color: context.cores.despesa,
                    width: 10,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemDaLegenda extends StatelessWidget {
  const _ItemDaLegenda({required this.rotulo, required this.cor});

  final String rotulo;
  final Color cor;

  @override
  Widget build(final BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox.square(
        dimension: 12,
        child: DecoratedBox(
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
      ),
      const SizedBox(width: Espacos.minimo),
      Text(rotulo),
    ],
  );
}
