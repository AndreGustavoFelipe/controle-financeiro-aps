import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NovaRecorrenciaView extends StatelessWidget {
  const NovaRecorrenciaView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<NovaRecorrenciaViewModel>(
        create: (_) => getIt<NovaRecorrenciaViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  final _valor = TextEditingController();
  final _descricao = TextEditingController();

  @override
  void dispose() {
    _valor.dispose();
    _descricao.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<NovaRecorrenciaViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        mostrarSucesso(context, 'Recorrência cadastrada.');
        fecharSeAtual(context);
      },
    );
    return TelaBase(
      titulo: 'Nova recorrência',
      rodape: BotaoAcao(
        rotulo: 'Salvar',
        ocupado: vm.salvar.running,
        bloqueio: vm.bloqueioDe(AcaoRecorrencia.salvar),
        aoBloqueado: () => vm.tentar(AcaoRecorrencia.salvar),
        onPressed: vm.salvar.execute,
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: ListView(
          padding: const EdgeInsets.all(Espacos.medio),
          children: [
            CampoRotulado(
              rotulo: 'Tipo',
              child: SegmentedButton<TipoLancamento>(
                segments: [
                  for (final tipo in const [
                    TipoLancamento.despesa,
                    TipoLancamento.receita,
                  ])
                    ButtonSegment(value: tipo, label: Text(tipo.rotulo)),
                ],
                selected: {vm.tipo},
                onSelectionChanged: (final escolhidos) =>
                    vm.alterarTipo(escolhidos.first),
              ),
            ),
            CampoRotulado(
              rotulo: 'Categoria',
              pendencia: vm.pendenciaDe(CampoRecorrencia.categoria),
              child: DropdownButtonFormField<int>(
                // A chave por tipo recria o campo vazio quando a VM limpa a
                // categoria.
                key: ValueKey(vm.tipo),
                initialValue: vm.categoriaId,
                isExpanded: true,
                hint: const Text('Escolha a categoria'),
                items: [
                  for (final categoria in vm.categoriasDoTipo)
                    DropdownMenuItem(
                      value: categoria.id,
                      child: Text(categoria.nome),
                    ),
                ],
                onChanged: vm.alterarCategoria,
              ),
            ),
            CampoRotulado(
              rotulo: 'Descrição',
              pendencia: vm.pendenciaDe(CampoRecorrencia.descricao),
              child: TextField(
                controller: _descricao,
                onChanged: vm.alterarDescricao,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoRecorrencia.valor),
              child: CampoDecimal(
                controller: _valor,
                aoMudar: (final valor) =>
                    vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
              ),
            ),
            CampoRotulado(
              rotulo: 'Periodicidade',
              child: SegmentedButton<Periodicidade>(
                segments: [
                  for (final periodicidade in Periodicidade.values)
                    ButtonSegment(
                      value: periodicidade,
                      label: Text(periodicidade.rotulo),
                    ),
                ],
                selected: {vm.periodicidade},
                onSelectionChanged: (final escolhidas) =>
                    vm.alterarPeriodicidade(escolhidas.first),
              ),
            ),
            CampoRotulado(
              rotulo: 'Data de início',
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => _escolherData(context, vm),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatarData(vm.dataInicio)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _escolherData(
    final BuildContext context,
    final NovaRecorrenciaViewModel vm,
  ) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.dataInicio,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) vm.alterarDataInicio(escolhida);
  }
}
