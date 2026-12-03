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
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final temCategorias = vm.pronto && vm.categorias.isNotEmpty;
    return TelaBase(
      titulo: 'Limites do mês',
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (temCategorias) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total do mês',
                    style: textos.labelLarge?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(formatarMoeda(vm.total), style: context.tipografia.valor),
              ],
            ),
            const SizedBox(height: Espacos.pequeno),
          ],
          BotaoAcao(
            rotulo: 'Salvar',
            ocupado: vm.salvar.running,
            bloqueio: vm.bloqueioDe(AcaoLimites.salvar),
            aoBloqueado: () => vm.tentar(AcaoLimites.salvar),
            onPressed: temCategorias ? vm.salvar.execute : null,
          ),
        ],
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.categorias.isEmpty
            ? const EstadoVazio(
                icone: Icons.category_outlined,
                titulo: 'Nenhuma categoria de despesa',
                mensagem:
                    'Crie uma categoria de despesa em Mais, Categorias, '
                    'para definir um limite.',
              )
            // Coluna, e não lista preguiçosa: todo campo fica construído para o
            // botão apagado achar e rolar até o que bloqueia.
            : SingleChildScrollView(
                padding: const EdgeInsets.all(Espacos.medio),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      formatarMes(vm.competencia),
                      style: context.tipografia.tituloDeSecao,
                    ),
                    const SizedBox(height: Espacos.minimo),
                    const TextoSecundario(
                      'Deixe em branco a categoria sem limite.',
                    ),
                    const SizedBox(height: Espacos.grande),
                    for (final (indice, (:categoria, :limite))
                        in vm.categorias.indexed)
                      _CampoDoLimite(
                        key: ValueKey(categoria.id),
                        rotulo: categoria.nome,
                        inicial: limite,
                        ultimo: indice == vm.categorias.length - 1,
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
    required this.ultimo,
    required this.pendencia,
    required this.aoMudar,
    super.key,
  });

  final String rotulo;
  final Decimal? inicial;
  final bool ultimo;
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
      textInputAction: widget.ultimo
          ? TextInputAction.done
          : TextInputAction.next,
      aoMudar: (final valor) =>
          widget.aoMudar(valor, vazio: _controle.text.trim().isEmpty),
    ),
  );
}
