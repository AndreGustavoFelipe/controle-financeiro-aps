import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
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
            padding: const EdgeInsets.fromLTRB(
              Espacos.medio,
              Espacos.medio,
              Espacos.medio,
              0,
            ),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Espacos.medio),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Comparacao(vm),
                    const SizedBox(height: Espacos.intermediario),
                    _Evolucao(vm),
                  ],
                ),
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
  Widget build(final BuildContext context) => CartaoSecao(
    titulo: 'Comparação com o mês anterior',
    child: vm.comparacao.isEmpty
        ? const _TextoSecundario('Sem despesas neste mês nem no anterior')
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (indice, item) in vm.comparacao.indexed) ...[
                if (indice > 0) const Divider(height: Espacos.grande),
                _LinhaDaComparacao(
                  item: item,
                  textoDaVariacao: vm.textoDaVariacao(item),
                ),
              ],
            ],
          ),
  );
}

class _LinhaDaComparacao extends StatelessWidget {
  const _LinhaDaComparacao({required this.item, required this.textoDaVariacao});

  final ComparacaoDaCategoria item;
  final String textoDaVariacao;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final secundario = tema.textTheme.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final (tom, icone) = switch (item.variacao) {
      null => (Tom.neutro, null),
      final v when v > Decimal.zero => (Tom.despesa, Icons.arrow_upward),
      final v when v < Decimal.zero => (Tom.receita, Icons.arrow_downward),
      _ => (Tom.neutro, Icons.remove),
    };
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.categoria, style: tema.textTheme.titleSmall),
              ),
              const SizedBox(width: Espacos.pequeno),
              Etiqueta(texto: textoDaVariacao, tom: tom, icone: icone),
            ],
          ),
          const SizedBox(height: Espacos.pequeno),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Este mês: ', style: secundario),
                TextSpan(
                  text: formatarMoeda(item.atual),
                  style: context.tipografia.valor,
                ),
              ],
            ),
          ),
          Text(
            'Mês anterior: ${formatarMoeda(item.anterior)}',
            style: secundario,
          ),
        ],
      ),
    );
  }
}

class _Evolucao extends StatelessWidget {
  const _Evolucao(this.vm);

  final AnaliseViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final evolucao = vm.evolucao;
    return CartaoSecao(
      titulo: 'Evolução dos últimos 6 meses',
      child: vm.evolucaoVazia
          ? const _TextoSecundario('Sem lançamentos nestes 6 meses')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A lista abaixo diz o mesmo em texto para o leitor de tela.
                ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: Espacos.medio,
                        runSpacing: Espacos.minimo,
                        children: [
                          _ItemDaLegenda(
                            rotulo: 'Receitas',
                            cor: context.cores.receita,
                          ),
                          _ItemDaLegenda(
                            rotulo: 'Despesas',
                            cor: context.cores.despesa,
                          ),
                        ],
                      ),
                      const SizedBox(height: Espacos.medio),
                      _GraficoDeBarras(evolucao),
                    ],
                  ),
                ),
                const SizedBox(height: Espacos.medio),
                for (final (indice, mes) in evolucao.reversed.indexed) ...[
                  if (indice > 0) const Divider(height: Espacos.medio),
                  _LinhaDoMes(mes: mes, escolhido: indice == 0),
                ],
              ],
            ),
    );
  }
}

class _LinhaDoMes extends StatelessWidget {
  const _LinhaDoMes({required this.mes, required this.escolhido});

  final TotaisDoMes mes;
  final bool escolhido;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final rotulo = textos.bodySmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final valor = context.tipografia.valor;
    TextSpan linha(final String nome, final Decimal total, final Color cor) =>
        TextSpan(
          children: [
            TextSpan(text: '$nome ', style: rotulo),
            TextSpan(
              text: formatarMoeda(total),
              style: valor.copyWith(color: cor),
            ),
          ],
        );
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              formatarMes(mes.mes),
              style: escolhido
                  ? textos.titleSmall
                  : textos.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
            ),
          ),
          const SizedBox(width: Espacos.pequeno),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text.rich(linha('Receitas', mes.receitas, context.cores.receita)),
              Text.rich(linha('Despesas', mes.despesas, context.cores.despesa)),
            ],
          ),
        ],
      ),
    );
  }
}

class _GraficoDeBarras extends StatelessWidget {
  const _GraficoDeBarras(this.evolucao);

  final List<TotaisDoMes> evolucao;

  static const _larguraDaBarra = 12.0;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final doMes = tema.textTheme.bodySmall?.copyWith(
      color: esquema.onSurfaceVariant,
    );
    final doEscolhido = tema.textTheme.labelLarge?.copyWith(
      color: esquema.onSurface,
    );
    const topo = BorderRadius.vertical(
      top: Radius.circular(_larguraDaBarra / 2),
    );
    BarChartRodData barra(final Decimal valor, final Color cor) =>
        BarChartRodData(
          toY: valor.toDouble(),
          color: cor,
          width: _larguraDaBarra,
          borderRadius: topo,
        );
    return SizedBox(
      height: 180,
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
                getTitlesWidget: (final valor, final meta) {
                  final indice = valor.toInt();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      formatarMesCurto(evolucao[indice].mes),
                      style: indice == evolucao.length - 1
                          ? doEscolhido
                          : doMes,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (final (indice, mes) in evolucao.indexed)
              BarChartGroupData(
                x: indice,
                barsSpace: Espacos.minimo,
                barRods: [
                  barra(mes.receitas, context.cores.receita),
                  barra(mes.despesas, context.cores.despesa),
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
      const SizedBox(width: Espacos.pequeno),
      Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _TextoSecundario extends StatelessWidget {
  const _TextoSecundario(this.texto);

  final String texto;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return Text(
      texto,
      style: tema.textTheme.bodyMedium?.copyWith(
        color: tema.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
