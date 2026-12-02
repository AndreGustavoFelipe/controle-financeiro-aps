import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NovaMetaView extends StatelessWidget {
  const NovaMetaView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<NovaMetaViewModel>(
        create: (_) => getIt<NovaMetaViewModel>(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  final _titulo = TextEditingController();
  final _valorAlvo = TextEditingController();

  @override
  void dispose() {
    _titulo.dispose();
    _valorAlvo.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<NovaMetaViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        mostrarSucesso(context, 'Meta criada.');
        fecharSeAtual(context);
      },
    );
    final prazo = vm.prazo;
    return TelaBase(
      titulo: 'Nova meta',
      rodape: BotaoAcao(
        rotulo: 'Salvar',
        ocupado: vm.salvar.running,
        bloqueio: vm.bloqueioDe(AcaoMeta.salvar),
        aoBloqueado: () => vm.tentar(AcaoMeta.salvar),
        onPressed: vm.salvar.execute,
      ),
      child: ListView(
        padding: const EdgeInsets.all(Espacos.medio),
        children: [
          CampoRotulado(
            rotulo: 'Título',
            pendencia: vm.pendenciaDe(CampoMeta.titulo),
            child: TextField(
              controller: _titulo,
              onChanged: vm.alterarTitulo,
              textCapitalization: TextCapitalization.sentences,
            ),
          ),
          CampoRotulado(
            rotulo: 'Valor-alvo',
            pendencia: vm.pendenciaDe(CampoMeta.valorAlvo),
            child: CampoDecimal(
              controller: _valorAlvo,
              aoMudar: (final valor) => vm.alterarValorAlvo(
                valor,
                vazio: _valorAlvo.text.trim().isEmpty,
              ),
            ),
          ),
          CampoRotulado(
            rotulo: 'Prazo (opcional)',
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => _escolherPrazo(context, vm),
                child: InputDecorator(
                  decoration: InputDecoration(
                    suffixIcon: prazo == null
                        ? const Icon(Icons.calendar_today_outlined)
                        : IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: 'Sem prazo',
                            onPressed: () => vm.alterarPrazo(null),
                          ),
                  ),
                  child: Text(
                    prazo == null ? 'Sem prazo' : formatarData(prazo),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _escolherPrazo(
    final BuildContext context,
    final NovaMetaViewModel vm,
  ) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.dataDoCalendario,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) vm.alterarPrazo(escolhida);
  }
}
