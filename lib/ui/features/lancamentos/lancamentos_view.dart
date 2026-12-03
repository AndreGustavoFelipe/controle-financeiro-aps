import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamentos_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class LancamentosView extends StatelessWidget {
  const LancamentosView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<LancamentosViewModel>(
        create: (_) => getIt<LancamentosViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LancamentosViewModel>();
    return TelaBase(
      titulo: 'Lançamentos',
      rodape: BotaoAcao(
        rotulo: 'Novo lançamento',
        icone: Icons.add,
        onPressed: () => _abrir(context, vm, Rotas.novoLancamento),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Filtros(),
            Expanded(
              child: vm.itens.isEmpty
                  ? EstadoVazio(
                      icone: Icons.receipt_long_outlined,
                      titulo: vm.filtrando
                          ? 'Nenhum lançamento neste filtro'
                          : 'Nenhum lançamento',
                      mensagem: vm.filtrando
                          ? 'Mude o período ou a categoria.'
                          : 'Registre sua primeira receita ou despesa.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        vertical: Espacos.pequeno,
                      ),
                      itemCount: vm.itens.length,
                      itemBuilder: (_, final i) => _Item(
                        vm.itens[i],
                        aoTocar: () => _abrir(
                          context,
                          vm,
                          Rotas.lancamento(vm.itens[i].lancamento.id),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrir(
    final BuildContext context,
    final LancamentosViewModel vm,
    final String rota,
  ) async {
    await context.push<void>(rota);
    await vm.ler();
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LancamentosViewModel>();
    final (de, ate) = (vm.de, vm.ate);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Espacos.medio,
        Espacos.medio,
        Espacos.medio,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CampoRotulado(
            rotulo: 'Período',
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: de == null || ate == null
                  ? ActionChip(
                      avatar: const Icon(Icons.date_range),
                      label: const Text('Todo o período'),
                      onPressed: () => _escolherPeriodo(context, vm),
                    )
                  : InputChip(
                      avatar: const Icon(Icons.date_range),
                      label: Text('${formatarData(de)} a ${formatarData(ate)}'),
                      onPressed: () => _escolherPeriodo(context, vm),
                      onDeleted: vm.limparPeriodo,
                      deleteButtonTooltipMessage: 'Limpar período',
                    ),
            ),
          ),
          CampoRotulado(
            rotulo: 'Categoria',
            child: DropdownButtonFormField<int?>(
              initialValue: vm.categoriaId,
              isExpanded: true,
              items: [
                const DropdownMenuItem(child: Text('Todas as categorias')),
                for (final categoria in vm.categorias)
                  DropdownMenuItem(
                    value: categoria.id,
                    child: Text(
                      categoria.ativa
                          ? categoria.nome
                          : '${categoria.nome} (desativada)',
                    ),
                  ),
              ],
              onChanged: vm.alterarCategoria,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _escolherPeriodo(
    final BuildContext context,
    final LancamentosViewModel vm,
  ) async {
    final (de, ate) = (vm.de, vm.ate);
    final escolhido = await showDateRangePicker(
      context: context,
      initialDateRange: de == null || ate == null
          ? null
          : DateTimeRange(start: de, end: ate),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhido != null) vm.alterarPeriodo(escolhido.start, escolhido.end);
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item, {required this.aoTocar});

  final LancamentoComCategoria item;
  final VoidCallback aoTocar;

  @override
  Widget build(final BuildContext context) {
    final (:lancamento, :categoria) = item;
    final receita = categoria.tipo == TipoLancamento.receita;
    final valor = receita
        ? '+${formatarMoeda(lancamento.valor)}'
        : formatarMoeda(-lancamento.valor);
    final data = formatarData(lancamento.dataLancamento);
    return ItemDeLista(
      titulo: categoria.nome,
      subtitulo: switch (lancamento.descricao) {
        final descricao? => '$data · $descricao',
        null => data,
      },
      icone: categoria.tipo.icone,
      tom: categoria.tipo.tom,
      fim: Text(
        valor,
        style: context.tipografia.valor.copyWith(
          color: receita ? context.cores.receita : context.cores.despesa,
        ),
      ),
      aoTocar: aoTocar,
    );
  }
}
