import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/model/progresso_meta.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/metas_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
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
        icone: Icons.add,
        onPressed: () => _abrir(context, vm, Rotas.novaMeta),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.metas.isEmpty
            ? const EstadoVazio(
                icone: Icons.flag_outlined,
                titulo: 'Nenhuma meta ainda',
                mensagem:
                    'Crie uma meta para juntar dinheiro para um objetivo e '
                    'acompanhe aqui quanto falta.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(Espacos.medio),
                itemCount: vm.metas.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: Espacos.intermediario),
                itemBuilder: (_, final i) {
                  final id = vm.metas[i].meta.id;
                  return _Cartao(
                    vm.metas[i],
                    aoTocar: () => _abrir(context, vm, Rotas.meta(id)),
                    aoAportar: () =>
                        _abrir(context, vm, Rotas.meta(id, aportar: true)),
                  );
                },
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
  const _Cartao(this.item, {required this.aoTocar, required this.aoAportar});

  final MetaComProgresso item;
  final VoidCallback aoTocar;
  final VoidCallback aoAportar;

  @override
  Widget build(final BuildContext context) {
    final (:meta, :acumulado, :percentual) = item;
    final textos = Theme.of(context).textTheme;
    final falta = faltaParaMeta(acumulado, meta.valorAlvo);
    final atingida = falta == Decimal.zero;
    final prazo = meta.prazo;
    return CartaoSecao(
      aoTocar: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinhaDeProgresso(
            titulo: Row(
              children: [
                IconeDestacado(
                  icone: Icons.flag_outlined,
                  tom: atingida ? Tom.receita : Tom.marca,
                ),
                const SizedBox(width: Espacos.intermediario),
                Expanded(
                  child: Text(
                    meta.titulo,
                    style: textos.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            percentual: percentual,
            cor: context.cores.progressoOk,
            rotulo: meta.titulo,
          ),
          const SizedBox(height: Espacos.pequeno),
          Text(
            '${formatarMoeda(acumulado)} de ${formatarMoeda(meta.valorAlvo)}',
            style: textos.bodyMedium,
          ),
          const SizedBox(height: Espacos.pequeno),
          Wrap(
            spacing: Espacos.medio,
            runSpacing: Espacos.pequeno,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (atingida)
                const Etiqueta(
                  texto: 'Meta atingida',
                  tom: Tom.receita,
                  icone: Icons.check_circle_outline,
                )
              else
                TextoSecundario('Faltam ${formatarMoeda(falta)}'),
              if (prazo != null)
                TextoSecundario(
                  'Prazo: ${formatarData(prazo)}',
                  icone: Icons.event_outlined,
                ),
            ],
          ),
          const SizedBox(height: Espacos.pequeno),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              onPressed: aoAportar,
              icon: const Icon(Icons.add),
              label: const Text('Aportar'),
            ),
          ),
        ],
      ),
    );
  }
}
