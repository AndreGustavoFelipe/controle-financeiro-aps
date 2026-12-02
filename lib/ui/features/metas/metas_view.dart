import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MetasView extends StatelessWidget {
  const MetasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<MetasViewModel>(
        create: (_) => getIt<MetasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MetasViewModel>();
    return TelaBase(
      titulo: 'Metas',
      rodape: BotaoAcao(
        rotulo: 'Nova meta',
        onPressed: () => _abrir(context, vm, Rotas.novaMeta),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.metas.isEmpty
            ? Center(
                child: Text(
                  'Nenhuma meta ainda',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espacos.medio),
                itemCount: vm.metas.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: Espacos.pequeno),
                itemBuilder: (_, final i) => _Cartao(
                  vm.metas[i],
                  aoTocar: () =>
                      _abrir(context, vm, Rotas.meta(vm.metas[i].meta.id)),
                ),
              ),
      ),
    );
  }

  Future<void> _abrir(
    final BuildContext context,
    final MetasViewModel vm,
    final String rota,
  ) async {
    await context.push<void>(rota);
    await vm.ler();
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao(this.item, {required this.aoTocar});

  final MetaComProgresso item;
  final VoidCallback aoTocar;

  @override
  Widget build(final BuildContext context) {
    final (:meta, :acumulado, :percentual) = item;
    final textos = Theme.of(context).textTheme;
    final prazo = meta.prazo;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(Espacos.medio),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(meta.titulo, style: textos.titleMedium)),
                  Text(
                    formatarPercentual(percentual),
                    style: textos.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: Espacos.pequeno),
              BarraDeProgresso(
                percentual: percentual,
                cor: context.cores.progressoOk,
                rotulo: meta.titulo,
              ),
              const SizedBox(height: Espacos.minimo),
              Text(
                '${formatarMoeda(acumulado)} de '
                '${formatarMoeda(meta.valorAlvo)}',
                style: textos.bodyMedium,
              ),
              if (prazo != null)
                Text('Prazo: ${formatarData(prazo)}', style: textos.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
