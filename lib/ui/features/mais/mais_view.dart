import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/mais/mais_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MaisView extends StatelessWidget {
  const MaisView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<MaisViewModel>(
        create: (_) => getIt<MaisViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  bool _visivel = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A aba continua viva quando escondida: ao voltar das pendências, a
    // contagem precisa refletir o que foi confirmado ou ignorado.
    final visivel = TickerMode.valuesOf(context).enabled;
    if (visivel && !_visivel) {
      final vm = context.read<MaisViewModel>();
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.ler());
    }
    _visivel = visivel;
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MaisViewModel>();
    ouvirResultado(context, vm.sair);
    final pendencias = vm.erroLeitura == null ? vm.pendencias : null;
    const preenchimento = EdgeInsets.symmetric(vertical: Espacos.pequeno);
    return TelaBase(
      titulo: 'Mais',
      child: ListView(
        padding: const EdgeInsets.all(Espacos.medio),
        children: [
          CartaoSecao(
            preenchimento: preenchimento,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (icone, titulo, subtitulo, rota) in const [
                  (
                    Icons.category_outlined,
                    'Categorias',
                    'Organize despesas e receitas',
                    Rotas.categorias,
                  ),
                  (
                    Icons.repeat,
                    'Recorrências',
                    'Lançamentos que se repetem',
                    Rotas.recorrencias,
                  ),
                  (
                    Icons.pending_actions_outlined,
                    'Pendências',
                    'Lançamentos a confirmar',
                    Rotas.pendencias,
                  ),
                  (
                    Icons.insights_outlined,
                    'Análise de gastos',
                    'Compare meses e veja a evolução',
                    Rotas.analise,
                  ),
                ])
                  _Opcao(
                    icone: icone,
                    titulo: titulo,
                    subtitulo: subtitulo,
                    contagem: rota == Rotas.pendencias ? pendencias : null,
                    aoTocar: () => context.push<void>(rota),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Espacos.grande),
          const CabecalhoDeSecao(titulo: 'Conta'),
          const SizedBox(height: Espacos.pequeno),
          CartaoSecao(
            preenchimento: preenchimento,
            child: ItemDeLista(
              titulo: 'Sair',
              icone: Icons.logout,
              aoTocar: vm.sair.running ? null : () => _sair(context, vm),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sair(final BuildContext context, final MaisViewModel vm) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Sair da conta?',
      mensagem: 'Para voltar, entre de novo com e-mail e senha.',
      rotuloConfirmar: 'Sair',
    );
    if (confirmou) await vm.sair.execute();
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.contagem,
    required this.aoTocar,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final int? contagem;
  final VoidCallback aoTocar;

  @override
  Widget build(final BuildContext context) {
    final contagem = this.contagem;
    const seta = Icon(Icons.chevron_right);
    final avisa = contagem != null && contagem > 0;
    return ItemDeLista(
      titulo: titulo,
      subtitulo: subtitulo,
      icone: icone,
      tom: avisa ? Tom.aviso : Tom.marca,
      fim: avisa
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Etiqueta(texto: '$contagem', tom: Tom.aviso),
                seta,
              ],
            )
          : seta,
      aoTocar: aoTocar,
    );
  }
}
