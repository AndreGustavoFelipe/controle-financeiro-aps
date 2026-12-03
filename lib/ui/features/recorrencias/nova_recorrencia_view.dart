import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/ui/features/recorrencias/partes_da_recorrencia.dart';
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
                child: SeletorDeTipo(tipo: vm.tipo, aoMudar: vm.alterarTipo),
              ),
            ),
            Expanded(child: _campos(vm)),
          ],
        ),
      ),
    );
  }

  Widget _campos(final NovaRecorrenciaViewModel vm) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      Espacos.medio,
      0,
      Espacos.medio,
      Espacos.medio,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampoRotulado(
          rotulo: 'Valor',
          pendencia: vm.pendenciaDe(CampoRecorrencia.valor),
          child: CampoDeValorEmDestaque(
            controller: _valor,
            aoMudar: (final valor) =>
                vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
          ),
        ),
        CampoRotulado(
          rotulo: 'Descrição',
          pendencia: vm.pendenciaDe(CampoRecorrencia.descricao),
          child: TextField(
            controller: _descricao,
            onChanged: vm.alterarDescricao,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
          ),
        ),
        CampoRotulado(
          rotulo: 'Categoria',
          pendencia: vm.pendenciaDe(CampoRecorrencia.categoria),
          child: ChipsDeCategoria(
            categorias: vm.categoriasDoTipo,
            escolhida: vm.categoriaId,
            aoEscolher: vm.alterarCategoria,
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
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
          ),
        ),
        CampoRotulado(
          rotulo: 'Data de início',
          child: CampoDeData(
            data: vm.dataInicio,
            aoEscolher: vm.alterarDataInicio,
          ),
        ),
      ],
    ),
  );
}
