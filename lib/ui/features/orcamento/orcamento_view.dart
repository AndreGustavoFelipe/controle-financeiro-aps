import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class OrcamentoView extends StatelessWidget {
  const OrcamentoView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<OrcamentoViewModel>(
        create: (_) => getIt<OrcamentoViewModel>()..ler(),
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
    // ao voltar, relê para contar o que foi lançado ou definido enquanto isso.
    final visivel = TickerMode.valuesOf(context).enabled;
    if (visivel && !_visivel) {
      final vm = context.read<OrcamentoViewModel>();
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.ler());
    }
    _visivel = visivel;
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<OrcamentoViewModel>();
    return TelaBase(
      titulo: 'Orçamento',
      rodape: BotaoAcao(
        rotulo: 'Definir limites',
        onPressed: () => context.push<void>(Rotas.limites(vm.competencia)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SeletorDeMes(vm),
          Expanded(
            child: ConteudoOuErro(
              pronto: vm.pronto,
              erro: vm.erroLeitura,
              aoTentarDeNovo: vm.ler,
              child: vm.categorias.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(Espacos.grande),
                        child: Text(
                          'Nenhum limite definido para este mês',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : _Acompanhamento(vm),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeletorDeMes extends StatelessWidget {
  const _SeletorDeMes(this.vm);

  final OrcamentoViewModel vm;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Espacos.pequeno),
    child: Row(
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
    ),
  );
}

class _Acompanhamento extends StatelessWidget {
  const _Acompanhamento(this.vm);

  final OrcamentoViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(Espacos.medio),
      children: [
        if (vm.total case final total?)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Espacos.medio),
              child: _Consumo(
                titulo: 'Total do mês',
                consumo: total,
                destaque: true,
              ),
            ),
          ),
        const SizedBox(height: Espacos.grande),
        for (final (:nome, :consumo) in vm.categorias)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacos.grande),
            child: _Consumo(titulo: nome, consumo: consumo),
          ),
        if (vm.alertas.isNotEmpty) ...[
          Text('Alertas do mês', style: textos.titleMedium),
          const SizedBox(height: Espacos.pequeno),
          for (final alerta in vm.alertas)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                alerta.faixa == FaixaAlerta.cem
                    ? Icons.error_outline
                    : Icons.warning_amber_outlined,
                color: _corDa(context, alerta.faixa),
              ),
              title: Text(textoDoAlerta(alerta)),
            ),
        ],
      ],
    );
  }
}

class _Consumo extends StatelessWidget {
  const _Consumo({
    required this.titulo,
    required this.consumo,
    this.destaque = false,
  });

  final String titulo;
  final Consumo consumo;
  final bool destaque;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final cor = _corDa(context, consumo.faixa);
    final percentual = switch (consumo.percentual) {
      final valor? => formatarPercentual(valor),
      null => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: destaque ? textos.titleMedium : textos.titleSmall,
              ),
            ),
            Text(
              percentual,
              style: textos.titleSmall?.copyWith(
                color: consumo.faixa == null ? null : cor,
              ),
            ),
          ],
        ),
        const SizedBox(height: Espacos.pequeno),
        LinearProgressIndicator(
          value: _fracao(consumo.percentual),
          color: cor,
          backgroundColor: tema.colorScheme.surfaceContainerHighest,
          minHeight: Espacos.pequeno,
          borderRadius: BorderRadius.circular(Espacos.minimo),
          semanticsLabel: titulo,
        ),
        const SizedBox(height: Espacos.minimo),
        Row(
          children: [
            Expanded(
              child: Text(
                '${formatarMoeda(consumo.gasto)} de '
                '${formatarMoeda(consumo.limite)}',
                style: destaque ? textos.titleMedium : textos.bodyMedium,
              ),
            ),
            if (consumo.faixa case final faixa?)
              Text(
                faixa.rotulo,
                style: textos.labelLarge?.copyWith(color: cor),
              ),
          ],
        ),
      ],
    );
  }

  static double _fracao(final Decimal? percentual) =>
      percentual == null ? 0 : (percentual.toDouble() / 100).clamp(0.0, 1.0);
}

Color _corDa(final BuildContext context, final FaixaAlerta? faixa) =>
    switch (faixa) {
      null => context.cores.progressoOk,
      FaixaAlerta.oitenta => context.cores.aviso,
      FaixaAlerta.cem => context.cores.bloqueio,
    };
