import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/categorias/categorias_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CategoriasView extends StatelessWidget {
  const CategoriasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<CategoriasViewModel>(
        create: (_) => getIt<CategoriasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<CategoriasViewModel>();
    ouvirResultado(
      context,
      vm.desativar,
      aoOk: (_) => mostrarSucesso(context, 'Categoria desativada.'),
    );
    final textos = Theme.of(context).textTheme;
    return TelaBase(
      titulo: 'Categorias',
      rodape: BotaoAcao(
        rotulo: 'Nova categoria',
        onPressed: () => _nova(context, vm),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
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
              child: CampoRotulado(
                rotulo: 'Tipo',
                child: SegmentedButton<TipoLancamento>(
                  segments: [
                    for (final tipo in const [
                      TipoLancamento.despesa,
                      TipoLancamento.receita,
                    ])
                      ButtonSegment(
                        value: tipo,
                        label: Text(tipo.rotuloPlural),
                      ),
                  ],
                  selected: {vm.tipo},
                  onSelectionChanged: (final escolhidos) =>
                      vm.alterarTipo(escolhidos.first),
                ),
              ),
            ),
            Expanded(
              child: vm.categoriasDoTipo.isEmpty
                  ? Center(
                      child: Text(
                        'Nenhuma categoria de '
                        '${vm.tipo.rotulo.toLowerCase()}',
                        style: textos.bodyLarge,
                      ),
                    )
                  : ListView.separated(
                      itemCount: vm.categoriasDoTipo.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, final i) => _Item(
                        vm.categoriasDoTipo[i],
                        ocupado: vm.desativar.running,
                        aoDesativar: () =>
                            _desativar(context, vm, vm.categoriasDoTipo[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _nova(
    final BuildContext context,
    final CategoriasViewModel vm,
  ) async {
    await context.push<void>(Rotas.novaCategoria(vm.tipo));
    await vm.ler();
  }

  Future<void> _desativar(
    final BuildContext context,
    final CategoriasViewModel vm,
    final Categoria categoria,
  ) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Desativar a categoria ${categoria.nome}?',
      mensagem: 'Ela continua nos lançamentos já feitos.',
      rotuloConfirmar: 'Desativar',
    );
    if (confirmou) await vm.desativar.execute(categoria.id);
  }
}

class _Item extends StatelessWidget {
  const _Item(
    this.categoria, {
    required this.ocupado,
    required this.aoDesativar,
  });

  final Categoria categoria;
  final bool ocupado;
  final VoidCallback aoDesativar;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return ListTile(
      title: Text(categoria.nome),
      trailing: categoria.ativa
          ? TextButton(
              onPressed: ocupado ? null : aoDesativar,
              child: const Text('Desativar'),
            )
          : Text(
              'Desativada',
              style: tema.textTheme.labelLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }
}
