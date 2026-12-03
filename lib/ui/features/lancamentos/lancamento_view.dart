import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/lancamentos/lancamento_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class LancamentoView extends StatelessWidget {
  const LancamentoView({this.id, super.key});

  final int? id;

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<LancamentoViewModel>(
        create: (_) => getIt<LancamentoViewModel>(param1: id)..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LancamentoViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        mostrarSucesso(context, vm.mensagemDeSucesso);
        fecharSeAtual(context);
      },
    );
    ouvirResultado(
      context,
      vm.excluir,
      aoOk: (_) {
        mostrarSucesso(context, 'Lançamento excluído.');
        fecharSeAtual(context);
      },
    );
    final ocupado = vm.salvar.running || vm.excluir.running;
    return TelaBase(
      titulo: vm.editando ? 'Editar lançamento' : 'Novo lançamento',
      acoes: [
        if (vm.editando && vm.pronto)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Excluir',
            onPressed: ocupado ? null : () => _excluir(context, vm),
          ),
      ],
      rodape: BotaoAcao(
        rotulo: 'Salvar',
        ocupado: ocupado,
        bloqueio: vm.bloqueioDe(AcaoLancamento.salvar),
        aoBloqueado: () => vm.tentar(AcaoLancamento.salvar),
        onPressed: vm.salvar.execute,
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: const _Formulario(),
      ),
    );
  }

  Future<void> _excluir(
    final BuildContext context,
    final LancamentoViewModel vm,
  ) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Excluir este lançamento?',
      mensagem: 'Esta ação não pode ser desfeita.',
      rotuloConfirmar: 'Excluir',
    );
    if (confirmou) await vm.excluir.execute();
  }
}

class _Formulario extends StatefulWidget {
  const _Formulario();

  @override
  State<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<_Formulario> {
  // Nasce depois da leitura: na edição, os campos abrem com o que foi gravado.
  late final TextEditingController _valor;
  late final TextEditingController _descricao;

  @override
  void initState() {
    super.initState();
    final vm = context.read<LancamentoViewModel>();
    _valor = TextEditingController(
      text: switch (vm.valor) {
        final valor? => formatarValor(valor),
        null => '',
      },
    );
    _descricao = TextEditingController(text: vm.descricao);
  }

  @override
  void dispose() {
    _valor.dispose();
    _descricao.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LancamentoViewModel>();
    return Column(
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
        Expanded(
          child: _Campos(valor: _valor, descricao: _descricao),
        ),
      ],
    );
  }
}

class _Campos extends StatelessWidget {
  const _Campos({required this.valor, required this.descricao});

  final TextEditingController valor;
  final TextEditingController descricao;

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<LancamentoViewModel>();
    return SingleChildScrollView(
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
            pendencia: vm.pendenciaDe(CampoLancamento.valor),
            child: _ValorGrande(
              child: CampoDecimal(
                controller: valor,
                aoMudar: (final lido) =>
                    vm.alterarValor(lido, vazio: valor.text.trim().isEmpty),
              ),
            ),
          ),
          CampoRotulado(
            rotulo: 'Data',
            child: CampoDeData(data: vm.data, aoEscolher: vm.alterarData),
          ),
          CampoRotulado(
            rotulo: 'Categoria',
            pendencia: vm.pendenciaDe(CampoLancamento.categoria),
            child: _ChipsDeCategoria(
              categorias: vm.categoriasDoTipo,
              escolhida: vm.categoriaId,
              aoEscolher: vm.alterarCategoria,
            ),
          ),
          CampoRotulado(
            rotulo: 'Descrição (opcional)',
            pendencia: vm.pendenciaDe(CampoLancamento.descricao),
            child: TextField(
              controller: descricao,
              onChanged: vm.alterarDescricao,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
          ),
        ],
      ),
    );
  }
}

// O CampoDecimal desenha o texto, a dica e o "R$" em bodyLarge; trocar esse
// estilo aqui deixa os três grandes sem mexer no componente.
class _ValorGrande extends StatelessWidget {
  const _ValorGrande({required this.child});

  final Widget child;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    return Theme(
      data: tema.copyWith(
        textTheme: tema.textTheme.copyWith(
          bodyLarge: context.tipografia.valorMedio,
        ),
      ),
      child: child,
    );
  }
}

class _ChipsDeCategoria extends StatelessWidget {
  const _ChipsDeCategoria({
    required this.categorias,
    required this.escolhida,
    required this.aoEscolher,
  });

  final List<Categoria> categorias;
  final int? escolhida;
  final ValueChanged<int> aoEscolher;

  @override
  Widget build(final BuildContext context) => Wrap(
    spacing: Espacos.pequeno,
    runSpacing: Espacos.pequeno,
    children: [
      for (final categoria in categorias)
        ChoiceChip(
          label: Text(
            categoria.ativa ? categoria.nome : '${categoria.nome} (desativada)',
          ),
          selected: categoria.id == escolhida,
          onSelected: (_) => aoEscolher(categoria.id),
        ),
    ],
  );
}
