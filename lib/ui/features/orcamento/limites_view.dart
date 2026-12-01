import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/orcamento/limites_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class LimitesView extends StatelessWidget {
  const LimitesView({this.competencia, super.key});

  final DateTime? competencia;

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<LimitesViewModel>(
        create: (_) => getIt<LimitesViewModel>(param1: competencia)..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LimitesViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        mostrarSucesso(context, vm.mensagemDeSucesso);
        fecharSeAtual(context);
      },
    );
    final textos = Theme.of(context).textTheme;
    return TelaBase(
      titulo: 'Limites do mês',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (vm.pronto) ...[
            Row(
              children: [
                Expanded(
                  child: Text('Total do mês', style: textos.titleMedium),
                ),
                Text(formatarMoeda(vm.total), style: textos.titleMedium),
              ],
            ),
            const SizedBox(height: Espacos.pequeno),
          ],
          BotaoAcao(
            rotulo: 'Salvar',
            ocupado: vm.salvar.running,
            bloqueio: vm.bloqueioDe(AcaoLimites.salvar),
            aoBloqueado: () => vm.tentar(AcaoLimites.salvar),
            onPressed: vm.pronto ? vm.salvar.execute : null,
          ),
        ],
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        // Coluna, e não lista preguiçosa: todo campo fica construído para o
        // botão apagado achar e rolar até o que bloqueia.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacos.medio),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(formatarMes(vm.competencia), style: textos.titleMedium),
              const SizedBox(height: Espacos.minimo),
              Text(
                'Deixe em branco a categoria sem limite.',
                style: textos.bodyMedium,
              ),
              const SizedBox(height: Espacos.medio),
              for (final (:categoria, :limite) in vm.categorias)
                _CampoDoLimite(
                  key: ValueKey(categoria.id),
                  rotulo: categoria.nome,
                  inicial: limite,
                  pendencia: vm.pendenciaDe(
                    CampoLimites.limite,
                    id: categoria.id,
                  ),
                  aoMudar: (final valor, {required final vazio}) =>
                      vm.alterarLimite(categoria.id, valor, vazio: vazio),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampoDoLimite extends StatefulWidget {
  const _CampoDoLimite({
    required this.rotulo,
    required this.inicial,
    required this.pendencia,
    required this.aoMudar,
    super.key,
  });

  final String rotulo;
  final Decimal? inicial;
  final Pendencia? pendencia;
  final void Function(Decimal? valor, {required bool vazio}) aoMudar;

  @override
  State<_CampoDoLimite> createState() => _CampoDoLimiteState();
}

class _CampoDoLimiteState extends State<_CampoDoLimite> {
  late final TextEditingController _controle = TextEditingController(
    text: switch (widget.inicial) {
      final valor? => formatarValor(valor),
      null => '',
    },
  );

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => CampoRotulado(
    rotulo: widget.rotulo,
    pendencia: widget.pendencia,
    child: CampoDecimal(
      controller: _controle,
      aoMudar: (final valor) =>
          widget.aoMudar(valor, vazio: _controle.text.trim().isEmpty),
    ),
  );
}
