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
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final secundario = textos.bodyMedium?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final falta = faltaParaMeta(acumulado, meta.valorAlvo);
    final atingida = falta == Decimal.zero;
    final prazo = meta.prazo;
    return CartaoSecao(
      aoTocar: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
              const SizedBox(width: Espacos.pequeno),
              Text(
                formatarPercentual(percentual),
                style: context.tipografia.valor,
              ),
            ],
          ),
          const SizedBox(height: Espacos.intermediario),
          BarraDeProgresso(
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
                Text('Faltam ${formatarMoeda(falta)}', style: secundario),
              if (prazo != null)
                _ComIcone(
                  icone: Icons.event_outlined,
                  texto: 'Prazo: ${formatarData(prazo)}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComIcone extends StatelessWidget {
  const _ComIcone({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final cor = tema.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: cor),
        const SizedBox(width: Espacos.minimo),
        Flexible(
          child: Text(
            texto,
            style: tema.textTheme.bodyMedium?.copyWith(color: cor),
          ),
        ),
      ],
    );
  }
}
