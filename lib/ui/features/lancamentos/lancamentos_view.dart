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
        onPressed: () => _novo(context, vm),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.itens.isEmpty
            ? Center(
                child: Text(
                  'Nenhum lançamento',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                itemCount: vm.itens.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, final i) => _Item(vm.itens[i]),
              ),
      ),
    );
  }

  Future<void> _novo(
    final BuildContext context,
    final LancamentosViewModel vm,
  ) async {
    await context.push<void>(Rotas.novoLancamento);
    await vm.ler();
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item);

  final LancamentoComCategoria item;

  @override
  Widget build(final BuildContext context) {
    final (:lancamento, :categoria) = item;
    final receita = categoria.tipo == TipoLancamento.receita;
    final valor = receita
        ? '+${formatarMoeda(lancamento.valor)}'
        : formatarMoeda(-lancamento.valor);
    final data = formatarData(lancamento.dataLancamento);
    return ListTile(
      title: Text(categoria.nome),
      subtitle: Text(switch (lancamento.descricao) {
        final descricao? => '$data · $descricao',
        null => data,
      }),
      trailing: Text(
        valor,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: receita ? context.cores.receita : context.cores.despesa,
        ),
      ),
      onTap: () => context.push<void>(Rotas.lancamento(lancamento.id)),
    );
  }
}
