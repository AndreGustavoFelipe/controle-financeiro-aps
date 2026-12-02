import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RecorrenciasView extends StatelessWidget {
  const RecorrenciasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<RecorrenciasViewModel>(
        create: (_) => getIt<RecorrenciasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<RecorrenciasViewModel>();
    ouvirResultado(
      context,
      vm.encerrar,
      aoOk: (_) => mostrarSucesso(context, 'Recorrência encerrada.'),
    );
    return TelaBase(
      titulo: 'Recorrências',
      rodape: BotaoAcao(
        rotulo: 'Nova recorrência',
        onPressed: () => _nova(context, vm),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.recorrencias.isEmpty
            ? Center(
                child: Text(
                  'Nenhuma recorrência cadastrada',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                itemCount: vm.recorrencias.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, final i) => _Item(
                  vm.recorrencias[i],
                  ocupado: vm.encerrar.running,
                  aoEncerrar: () => _encerrar(context, vm, vm.recorrencias[i]),
                ),
              ),
      ),
    );
  }

  Future<void> _nova(
    final BuildContext context,
    final RecorrenciasViewModel vm,
  ) async {
    await context.push<void>(Rotas.novaRecorrencia);
    await vm.ler();
  }

  Future<void> _encerrar(
    final BuildContext context,
    final RecorrenciasViewModel vm,
    final RecorrenciaComCategoria item,
  ) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Encerrar a recorrência ${item.recorrencia.descricao}?',
      mensagem:
          'Ela deixa de gerar ocorrências. As pendências já geradas '
          'continuam.',
      rotuloConfirmar: 'Encerrar',
    );
    if (confirmou) await vm.encerrar.execute(item.recorrencia.id);
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item, {required this.ocupado, required this.aoEncerrar});

  final RecorrenciaComCategoria item;
  final bool ocupado;
  final VoidCallback aoEncerrar;

  @override
  Widget build(final BuildContext context) {
    final (:recorrencia, :categoria) = item;
    final tema = Theme.of(context);
    final receita = categoria.tipo == TipoLancamento.receita;
    return ListTile(
      isThreeLine: true,
      title: Text(recorrencia.descricao),
      subtitle: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: formatarMoeda(recorrencia.valor),
              style: TextStyle(
                color: receita ? context.cores.receita : context.cores.despesa,
              ),
            ),
            TextSpan(text: ' · ${categoria.nome}\n'),
            TextSpan(
              text:
                  '${recorrencia.periodicidade.rotulo}, desde '
                  '${formatarData(recorrencia.dataInicio)}',
            ),
          ],
        ),
      ),
      trailing: recorrencia.ativa
          ? TextButton(
              onPressed: ocupado ? null : aoEncerrar,
              child: const Text('Encerrar'),
            )
          : Text(
              'Encerrada',
              style: tema.textTheme.labelLarge?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }
}
