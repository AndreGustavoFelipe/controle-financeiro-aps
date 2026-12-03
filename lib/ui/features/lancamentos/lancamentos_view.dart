import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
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
                  ? vm.filtrando
                        ? EstadoVazio(
                            icone: Icons.receipt_long_outlined,
                            titulo: 'Nenhum lançamento neste filtro',
                            mensagem: 'Mude o período ou a categoria.',
                            rotuloDaAcao: 'Limpar filtros',
                            aoAgir: vm.limparFiltros,
                          )
                        : const EstadoVazio(
                            icone: Icons.receipt_long_outlined,
                            titulo: 'Nenhum lançamento',
                            mensagem:
                                'Registre sua primeira receita ou despesa.',
                          )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        vertical: Espacos.pequeno,
                      ),
                      itemCount: vm.grupos.length,
                      itemBuilder: (_, final i) => _Grupo(
                        vm.grupos[i],
                        primeiro: i == 0,
                        aoTocar: (final id) =>
                            _abrir(context, vm, Rotas.lancamento(id)),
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
    final categoria = vm.categoriaEscolhida;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        Espacos.medio,
        Espacos.pequeno,
        Espacos.medio,
        0,
      ),
      child: Row(
        children: [
          if (de == null || ate == null)
            ActionChip(
              avatar: const Icon(Icons.date_range),
              label: const Text('Todo o período'),
              onPressed: () => _escolherPeriodo(context, vm),
            )
          else
            InputChip(
              avatar: const Icon(Icons.date_range),
              label: Text('${formatarData(de)} a ${formatarData(ate)}'),
              onPressed: () => _escolherPeriodo(context, vm),
              onDeleted: vm.limparPeriodo,
              deleteButtonTooltipMessage: 'Limpar período',
            ),
          const SizedBox(width: Espacos.pequeno),
          if (categoria == null)
            ActionChip(
              avatar: const Icon(Icons.sell_outlined),
              label: const Text('Todas as categorias'),
              onPressed: () => _escolherCategoria(context, vm),
            )
          else
            InputChip(
              avatar: const Icon(Icons.sell_outlined),
              label: Text(_nomeDa(categoria)),
              onPressed: () => _escolherCategoria(context, vm),
              onDeleted: () => vm.alterarCategoria(null),
              deleteButtonTooltipMessage: 'Limpar categoria',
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

  Future<void> _escolherCategoria(
    final BuildContext context,
    final LancamentosViewModel vm,
  ) async {
    // O id vem embrulhado: "Todas" (nulo) não se confunde com fechar a folha.
    final escolha = await showModalBottomSheet<({int? id})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FolhaDeCategorias(
        categorias: vm.categorias,
        escolhida: vm.categoriaId,
      ),
    );
    if (escolha != null) vm.alterarCategoria(escolha.id);
  }
}

class _FolhaDeCategorias extends StatelessWidget {
  const _FolhaDeCategorias({required this.categorias, required this.escolhida});

  final List<Categoria> categorias;
  final int? escolhida;

  @override
  Widget build(final BuildContext context) {
    void escolher(final int? id) => Navigator.pop(context, (id: id));
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Espacos.grande,
          0,
          Espacos.grande,
          Espacos.grande,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Filtrar por categoria',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Espacos.medio),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChoiceChip(
                label: const Text('Todas as categorias'),
                selected: escolhida == null,
                onSelected: (_) => escolher(null),
              ),
            ),
            for (final tipo in [TipoLancamento.despesa, TipoLancamento.receita])
              if (categorias.where((final c) => c.tipo == tipo)
                  case final doTipo when doTipo.isNotEmpty) ...[
                const SizedBox(height: Espacos.grande),
                CabecalhoDeSecao(titulo: tipo.rotuloPlural),
                const SizedBox(height: Espacos.pequeno),
                Wrap(
                  spacing: Espacos.pequeno,
                  runSpacing: Espacos.pequeno,
                  children: [
                    for (final categoria in doTipo)
                      ChoiceChip(
                        label: Text(_nomeDa(categoria)),
                        selected: categoria.id == escolhida,
                        onSelected: (_) => escolher(categoria.id),
                      ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );
  }
}

String _nomeDa(final Categoria categoria) =>
    categoria.ativa ? categoria.nome : '${categoria.nome} (desativada)';

class _Grupo extends StatelessWidget {
  const _Grupo(this.grupo, {required this.primeiro, required this.aoTocar});

  final GrupoDoDia grupo;
  final bool primeiro;
  final ValueChanged<int> aoTocar;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(
          Espacos.medio,
          primeiro ? Espacos.pequeno : Espacos.grande,
          Espacos.medio,
          Espacos.minimo,
        ),
        child: CabecalhoDeSecao(titulo: grupo.rotulo),
      ),
      for (final item in grupo.itens)
        _Item(item, aoTocar: () => aoTocar(item.lancamento.id)),
    ],
  );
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
    return ItemDeLista(
      titulo: categoria.nome,
      subtitulo: switch (lancamento.descricao) {
        final descricao? when descricao.isNotEmpty => descricao,
        _ => null,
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
