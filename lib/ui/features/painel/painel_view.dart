import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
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
    return TelaBase(
      titulo: 'Painel',
      rodape: BotaoAcao(
        rotulo: 'Novo lançamento',
        icone: Icons.add,
        onPressed: () => context.push<void>(Rotas.novoLancamento),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacos.medio),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Saldo(vm.saldo),
              const SizedBox(height: Espacos.intermediario),
              SeletorDeMes(
                competencia: vm.competencia,
                aoAnterior: vm.mesAnterior,
                aoProximo: vm.proximoMes,
              ),
              const SizedBox(height: Espacos.intermediario),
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
                const EstadoVazio(
                  icone: Icons.receipt_long_outlined,
                  titulo: 'Sem lançamentos neste mês',
                  mensagem:
                      'Toque em Novo lançamento para registrar uma receita '
                      'ou despesa.',
                )
              else ...[
                _Resumo(receitas: vm.receitas, despesas: vm.despesas),
                if (vm.alertas > 0) ...[
                  const SizedBox(height: Espacos.intermediario),
                  _Alertas(vm.alertas),
                ],
                const SizedBox(height: Espacos.intermediario),
                _DespesasPorCategoria(vm.despesasPorCategoria),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Saldo extends StatelessWidget {
  const _Saldo(this.saldo);

  final Decimal saldo;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return CartaoSecao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValorEmDestaque(
            rotulo: 'Saldo atual',
            valor: saldo,
            tom: saldo < Decimal.zero ? Tom.despesa : null,
          ),
          const SizedBox(height: Espacos.minimo),
          Text(
            'Receitas menos despesas até hoje',
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Resumo extends StatelessWidget {
  const _Resumo({required this.receitas, required this.despesas});

  final Decimal receitas;
  final Decimal despesas;

  @override
  Widget build(final BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (indice, (tipo, rotulo, valor)) in [
        (TipoLancamento.receita, 'Receitas', receitas),
        (TipoLancamento.despesa, 'Despesas', despesas),
      ].indexed) ...[
        if (indice > 0) const SizedBox(width: Espacos.intermediario),
        Expanded(
          child: CartaoSecao(
            child: ValorEmDestaque(
              rotulo: rotulo,
              valor: valor,
              tamanho: TamanhoDoValor.medio,
              tom: tipo.tom,
              icone: tipo.icone,
            ),
          ),
        ),
      ],
    ],
  );
}

class _Alertas extends StatelessWidget {
  const _Alertas(this.quantidade);

  final int quantidade;

  @override
  Widget build(final BuildContext context) => CartaoSecao(
    preenchimento: const EdgeInsets.symmetric(vertical: Espacos.minimo),
    aoTocar: () => context.go(Rotas.orcamento),
    child: ItemDeLista(
      icone: Icons.warning_amber_rounded,
      tom: Tom.aviso,
      titulo: quantidade == 1
          ? '1 alerta neste mês'
          : '$quantidade alertas neste mês',
      subtitulo: 'Veja no Orçamento',
      fim: const Icon(Icons.chevron_right),
    ),
  );
}

class _DespesasPorCategoria extends StatelessWidget {
  const _DespesasPorCategoria(this.gastos);

  final List<GastoDaCategoria> gastos;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final paleta = context.paletaDoGrafico;
    Color corDe(final int indice) => paleta[indice % paleta.length];
    return CartaoSecao(
      titulo: 'Despesas por categoria',
      acao: TextButton(
        onPressed: () => context.push<void>(Rotas.analise),
        child: const Text('Ver análise'),
      ),
      child: gastos.isEmpty
          ? Text(
              'Nenhuma despesa neste mês.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A legenda abaixo diz o mesmo em texto para o leitor de tela.
                ExcludeSemantics(
                  child: Center(
                    child: SizedBox.square(
                      dimension: 160,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 48,
                          sectionsSpace: 2,
                          pieTouchData: PieTouchData(enabled: false),
                          sections: [
                            for (final (indice, gasto) in gastos.indexed)
                              PieChartSectionData(
                                value: gasto.valor.toDouble(),
                                color: corDe(indice),
                                radius: 28,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Espacos.medio),
                for (final (indice, gasto) in gastos.indexed)
                  _ItemDaLegenda(cor: corDe(indice), gasto: gasto),
              ],
            ),
    );
  }
}

class _ItemDaLegenda extends StatelessWidget {
  const _ItemDaLegenda({required this.cor, required this.gasto});

  final Color cor;
  final GastoDaCategoria gasto;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Espacos.minimo),
        child: Row(
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 12,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
                ),
              ),
            ),
            const SizedBox(width: Espacos.pequeno),
            Expanded(
              child: Text(gasto.categoria, style: tema.textTheme.bodyMedium),
            ),
            const SizedBox(width: Espacos.pequeno),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatarMoeda(gasto.valor),
                    style: context.tipografia.valor,
                  ),
                  TextSpan(
                    text: ' · ${formatarPercentual(gasto.percentual)}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
