import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/categorias/nova_categoria_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NovaCategoriaView extends StatelessWidget {
  const NovaCategoriaView({this.tipo, super.key});

  final TipoLancamento? tipo;

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<NovaCategoriaViewModel>(
        create: (_) => getIt<NovaCategoriaViewModel>(param1: tipo)..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  final _nome = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<NovaCategoriaViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        mostrarSucesso(context, 'Categoria criada.');
        fecharSeAtual(context);
      },
    );
    return TelaBase(
      titulo: 'Nova categoria',
      rodape: BotaoAcao(
        rotulo: 'Salvar',
        ocupado: vm.salvar.running,
        bloqueio: vm.bloqueioDe(AcaoNovaCategoria.salvar),
        aoBloqueado: () => vm.tentar(AcaoNovaCategoria.salvar),
        onPressed: vm.pronto ? vm.salvar.execute : null,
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
              rotulo: 'Nome',
              pendencia: vm.pendenciaDe(CampoNovaCategoria.nome),
              child: TextField(
                controller: _nome,
                onChanged: vm.alterarNome,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
