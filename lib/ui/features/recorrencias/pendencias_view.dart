import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/partes_da_recorrencia.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PendenciasView extends StatelessWidget {
  const PendenciasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<PendenciasViewModel>(
        create: (_) => getIt<PendenciasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<PendenciasViewModel>();
    ouvirResultado(
      context,
      vm.confirmar,
      aoOk: (final confirmou) {
        if (confirmou) mostrarSucesso(context, vm.mensagemDeSucesso);
      },
    );
    ouvirResultado(
      context,
      vm.ignorar,
      aoOk: (_) => mostrarSucesso(context, 'Ocorrência ignorada.'),
    );
    final tema = Theme.of(context);
    final ocupado = vm.confirmar.running || vm.ignorar.running;
    return TelaBase(
      titulo: 'Pendências',
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.pendentes.isEmpty
            ? const EstadoVazio(
                icone: Icons.task_alt,
                titulo: 'Não há ocorrências a confirmar',
                mensagem: 'Quando uma recorrência vencer, ela aparece aqui.',
              )
            : ListView(
                padding: const EdgeInsets.all(Espacos.medio),
                children: [
                  Text(
                    'Confirme para registrar o lançamento ou ignore se não '
                    'aconteceu.',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final pendente in vm.pendentes) ...[
                    const SizedBox(height: Espacos.intermediario),
                    _Cartao(
                      pendente,
                      ocupado: ocupado,
                      aoConfirmar: () => _confirmar(context, vm, pendente),
                      aoIgnorar: () => _ignorar(context, vm, pendente),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Future<void> _confirmar(
    final BuildContext context,
    final PendenciasViewModel vm,
    final OcorrenciaComRecorrencia pendente,
  ) async {
    vm.escolher(pendente);
    final confirmou = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider<PendenciasViewModel>.value(
        value: vm,
        child: _Folha(pendente),
      ),
    );
    if (confirmou ?? false) await vm.confirmar.execute();
  }

  Future<void> _ignorar(
    final BuildContext context,
    final PendenciasViewModel vm,
    final OcorrenciaComRecorrencia pendente,
  ) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Ignorar esta ocorrência?',
      mensagem: 'Ela sai da lista e não vira lançamento.',
      rotuloConfirmar: 'Ignorar',
    );
    if (!confirmou) return;
    vm.escolher(pendente);
    await vm.ignorar.execute();
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao(
    this.pendente, {
    required this.ocupado,
    required this.aoConfirmar,
    required this.aoIgnorar,
  });

  final OcorrenciaComRecorrencia pendente;
  final bool ocupado;
  final VoidCallback aoConfirmar;
  final VoidCallback aoIgnorar;

  @override
  Widget build(final BuildContext context) {
    final (:ocorrencia, :recorrencia, :categoria) = pendente;
    return CartaoComAcoes(
      item: ItemDeLista(
        titulo: recorrencia.descricao,
        subtitulo:
            'Prevista para ${formatarData(ocorrencia.dataPrevista)} · '
            '${categoria.nome}',
        icone: categoria.tipo.icone,
        tom: categoria.tipo.tom,
        fim: ValorDoTipo(valor: recorrencia.valor, tipo: categoria.tipo),
      ),
      acoes: [
        TextButton(
          onPressed: ocupado ? null : aoIgnorar,
          child: const Text('Ignorar'),
        ),
        FilledButton.tonal(
          onPressed: ocupado ? null : aoConfirmar,
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}

class _Folha extends StatefulWidget {
  const _Folha(this.pendente);

  final OcorrenciaComRecorrencia pendente;

  @override
  State<_Folha> createState() => _FolhaState();
}

class _FolhaState extends State<_Folha> {
  late final TextEditingController _valor;

  @override
  void initState() {
    super.initState();
    final valor = context.read<PendenciasViewModel>().valor;
    _valor = TextEditingController(
      text: valor == null ? '' : formatarValor(valor),
    );
  }

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<PendenciasViewModel>();
    final tema = Theme.of(context);
    final data = vm.data;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Espacos.grande,
          0,
          Espacos.grande,
          Espacos.grande + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Confirmar ocorrência', style: tema.textTheme.titleLarge),
            const SizedBox(height: Espacos.minimo),
            Text(
              widget.pendente.recorrencia.descricao,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Espacos.grande),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoOcorrencia.valor),
              child: CampoDeValorEmDestaque(
                controller: _valor,
                aoMudar: (final valor) =>
                    vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
              ),
            ),
            CampoRotulado(
              rotulo: 'Data',
              child: CampoDeData(data: data, aoEscolher: vm.alterarData),
            ),
            const SizedBox(height: Espacos.pequeno),
            BotaoAcao(
              rotulo: 'Confirmar',
              bloqueio: vm.bloqueioDe(AcaoOcorrencia.confirmar),
              aoBloqueado: () => vm.tentar(AcaoOcorrencia.confirmar),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
