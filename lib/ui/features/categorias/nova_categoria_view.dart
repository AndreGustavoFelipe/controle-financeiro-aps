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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Espacos.medio),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoRotulado(
                rotulo: 'Tipo',
                child: SeletorDeTipo(tipo: vm.tipo, aoMudar: vm.alterarTipo),
              ),
              CampoRotulado(
                rotulo: 'Nome',
                pendencia: vm.pendenciaDe(CampoNovaCategoria.nome),
                child: TextField(
                  controller: _nome,
                  onChanged: vm.alterarNome,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Ex.: Academia'),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (vm.pronto) vm.salvar.execute();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
