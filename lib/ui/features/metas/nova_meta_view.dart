import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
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
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ex.: Reserva de emergência',
              ),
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
            child: CampoDeData(
              data: vm.prazo,
              aoEscolher: vm.alterarPrazo,
              abrirEm: vm.dataDoCalendario,
              textoVazio: 'Sem prazo',
              aoLimpar: () => vm.alterarPrazo(null),
              rotuloLimpar: 'Sem prazo',
            ),
          ),
        ],
      ),
    );
  }
}
