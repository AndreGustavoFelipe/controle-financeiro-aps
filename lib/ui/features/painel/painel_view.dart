import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/painel/painel_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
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
            _SeletorDeMes(vm),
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

class _SeletorDeMes extends StatelessWidget {
  const _SeletorDeMes(this.vm);

  final PainelViewModel vm;

  @override
  Widget build(final BuildContext context) => Row(
    children: [
      IconButton(
        icon: const Icon(Icons.chevron_left),
        tooltip: 'Mês anterior',
        onPressed: vm.mesAnterior,
      ),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            formatarMes(vm.competencia),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right),
        tooltip: 'Próximo mês',
        onPressed: vm.proximoMes,
      ),
    ],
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
