import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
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
    return ListView(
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
          rotulo: 'Valor',
          pendencia: vm.pendenciaDe(CampoLancamento.valor),
          child: CampoDecimal(
            controller: _valor,
            aoMudar: (final valor) =>
                vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
          ),
        ),
        CampoRotulado(
          rotulo: 'Data',
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => _escolherData(context, vm),
              child: InputDecorator(
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(formatarData(vm.data)),
              ),
            ),
          ),
        ),
        CampoRotulado(
          rotulo: 'Categoria',
          pendencia: vm.pendenciaDe(CampoLancamento.categoria),
          child: DropdownButtonFormField<int>(
            // O campo guarda a escolha consigo: a chave por tipo o recria
            // vazio quando a VM limpa a categoria.
            key: ValueKey(vm.tipo),
            initialValue: vm.categoriaId,
            isExpanded: true,
            hint: const Text('Escolha a categoria'),
            items: [
              for (final categoria in vm.categoriasDoTipo)
                DropdownMenuItem(
                  value: categoria.id,
                  child: Text(
                    categoria.ativa
                        ? categoria.nome
                        : '${categoria.nome} (desativada)',
                  ),
                ),
            ],
            onChanged: vm.alterarCategoria,
          ),
        ),
        CampoRotulado(
          rotulo: 'Descrição (opcional)',
          pendencia: vm.pendenciaDe(CampoLancamento.descricao),
          child: TextField(
            controller: _descricao,
            onChanged: vm.alterarDescricao,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }

  Future<void> _escolherData(
    final BuildContext context,
    final LancamentoViewModel vm,
  ) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) vm.alterarData(escolhida);
  }
}
