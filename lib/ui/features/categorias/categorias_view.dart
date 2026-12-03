import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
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
    final ativas = vm.ativasDoTipo;
    final desativadas = vm.desativadasDoTipo;
    return TelaBase(
      titulo: 'Categorias',
      rodape: BotaoAcao(
        rotulo: 'Nova categoria',
        icone: Icons.add,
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
                Espacos.pequeno,
              ),
              child: SeletorDeTipo(
                tipo: vm.tipo,
                aoMudar: vm.alterarTipo,
                plural: true,
              ),
            ),
            Expanded(
              child: ativas.isEmpty && desativadas.isEmpty
                  ? EstadoVazio(
                      icone: Icons.category_outlined,
                      titulo:
                          'Nenhuma categoria de '
                          '${vm.tipo.rotulo.toLowerCase()}',
                      mensagem: 'Toque em "Nova categoria" para criar uma.',
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        vertical: Espacos.pequeno,
                      ),
                      children: [
                        for (final categoria in ativas)
                          ItemDeLista(
                            titulo: categoria.nome,
                            icone: categoria.tipo.icone,
                            tom: categoria.tipo.tom,
                            fim: TextButton(
                              onPressed: vm.desativar.running
                                  ? null
                                  : () => _desativar(context, vm, categoria),
                              child: const Text('Desativar'),
                            ),
                          ),
                        if (desativadas.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.fromLTRB(
                              Espacos.medio,
                              Espacos.grande,
                              Espacos.medio,
                              Espacos.pequeno,
                            ),
                            child: CabecalhoDeSecao(titulo: 'Desativadas'),
                          ),
                          for (final categoria in desativadas)
                            ItemDeLista(
                              titulo: categoria.nome,
                              icone: categoria.tipo.icone,
                              fim: const Etiqueta(texto: 'Desativada'),
                            ),
                        ],
                      ],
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
      mensagem:
          'Ela deixa de aparecer em novos lançamentos e continua nos '
          'lançamentos já feitos.',
      rotuloConfirmar: 'Desativar',
    );
    if (confirmou) await vm.desativar.execute(categoria.id);
  }
}
