import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/orcamento/orcamento_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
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
        icone: Icons.tune,
        onPressed: () => context.push<void>(Rotas.limites(vm.competencia)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacos.medio,
              Espacos.pequeno,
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
              child: vm.categorias.isEmpty
                  ? const EstadoVazio(
                      icone: Icons.savings_outlined,
                      titulo: 'Nenhum limite definido para este mês',
                      mensagem:
                          'Defina quanto quer gastar em cada categoria e '
                          'acompanhe aqui quanto já usou.',
                    )
                  : _Acompanhamento(vm),
            ),
          ),
        ],
      ),
    );
  }
}

class _Acompanhamento extends StatelessWidget {
  const _Acompanhamento(this.vm);

  final OrcamentoViewModel vm;

  @override
  Widget build(final BuildContext context) {
    const margem = EdgeInsets.symmetric(horizontal: Espacos.medio);
    // Sem margem lateral na lista: o ItemDeLista já traz a dele e assim o ícone
    // do alerta fica alinhado com a borda dos cartões.
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Espacos.medio),
      children: [
        if (vm.total case final total?) ...[
          Padding(
            padding: margem,
            child: CartaoSecao(child: _Total(total)),
          ),
          const SizedBox(height: Espacos.intermediario),
        ],
        Padding(
          padding: margem,
          child: CartaoSecao(
            titulo: 'Por categoria',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (indice, (:nome, :consumo))
                    in vm.categorias.indexed) ...[
                  if (indice > 0) const SizedBox(height: Espacos.medio),
                  _ConsumoDaCategoria(nome: nome, consumo: consumo),
                ],
              ],
            ),
          ),
        ),
        if (vm.alertas.isNotEmpty) ...[
          const SizedBox(height: Espacos.grande),
          const Padding(
            padding: margem,
            child: CabecalhoDeSecao(titulo: 'Alertas do mês'),
          ),
          const SizedBox(height: Espacos.minimo),
          for (final alerta in vm.alertas)
            ItemDeLista(
              icone: alerta.faixa._icone,
              tom: alerta.faixa._tom,
              titulo: textoDoAlerta(alerta),
            ),
        ],
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.consumo);

  final Consumo consumo;

  @override
  Widget build(final BuildContext context) {
    final tipografia = context.tipografia;
    final faixa = consumo.faixa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Total do mês', style: tipografia.tituloDeSecao),
            ),
            if (consumo.percentual case final percentual?)
              Text(
                formatarPercentual(percentual),
                style: tipografia.valorMedio.copyWith(
                  color: faixa == null
                      ? Theme.of(context).colorScheme.onSurface
                      : _corDa(context, faixa),
                ),
              ),
          ],
        ),
        const SizedBox(height: Espacos.intermediario),
        BarraDeProgresso(
          percentual: consumo.percentual,
          cor: _corDa(context, faixa),
          rotulo: 'Total do mês',
        ),
        const SizedBox(height: Espacos.intermediario),
        _GastoDoLimite(consumo: consumo, estilo: tipografia.valor),
      ],
    );
  }
}

class _ConsumoDaCategoria extends StatelessWidget {
  const _ConsumoDaCategoria({required this.nome, required this.consumo});

  final String nome;
  final Consumo consumo;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final faixa = consumo.faixa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(nome, style: tema.textTheme.titleSmall)),
            if (consumo.percentual case final percentual?)
              Text(
                formatarPercentual(percentual),
                style: context.tipografia.valor.copyWith(
                  color: faixa == null
                      ? tema.colorScheme.onSurface
                      : _corDa(context, faixa),
                ),
              ),
          ],
        ),
        const SizedBox(height: Espacos.pequeno),
        BarraDeProgresso(
          percentual: consumo.percentual,
          cor: _corDa(context, faixa),
          rotulo: nome,
        ),
        const SizedBox(height: Espacos.pequeno),
        _GastoDoLimite(
          consumo: consumo,
          estilo: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _GastoDoLimite extends StatelessWidget {
  const _GastoDoLimite({required this.consumo, required this.estilo});

  final Consumo consumo;
  final TextStyle? estilo;

  @override
  Widget build(final BuildContext context) => Wrap(
    spacing: Espacos.pequeno,
    runSpacing: Espacos.minimo,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        '${formatarMoeda(consumo.gasto)} de ${formatarMoeda(consumo.limite)}',
        style: estilo,
      ),
      if (consumo.faixa case final faixa?)
        Etiqueta(texto: faixa.rotulo, tom: faixa._tom, icone: faixa._icone),
    ],
  );
}

extension on FaixaAlerta {
  Tom get _tom => switch (this) {
    FaixaAlerta.oitenta => Tom.aviso,
    FaixaAlerta.cem => Tom.bloqueio,
  };

  IconData get _icone => switch (this) {
    FaixaAlerta.oitenta => Icons.warning_amber_rounded,
    FaixaAlerta.cem => Icons.error_outline,
  };
}

Color _corDa(final BuildContext context, final FaixaAlerta? faixa) =>
    switch (faixa) {
      null => context.cores.progressoOk,
      final faixa => context.tom(faixa._tom).frente,
    };
