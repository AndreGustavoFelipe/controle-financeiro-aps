import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/config/router.dart';
import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/partes_da_recorrencia.dart';
import 'package:controle_financeiro/ui/features/recorrencias/recorrencias_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RecorrenciasView extends StatelessWidget {
  const RecorrenciasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<RecorrenciasViewModel>(
        create: (_) => getIt<RecorrenciasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<RecorrenciasViewModel>();
    ouvirResultado(
      context,
      vm.encerrar,
      aoOk: (_) => mostrarSucesso(context, 'Recorrência encerrada.'),
    );
    return TelaBase(
      titulo: 'Recorrências',
      rodape: BotaoAcao(
        rotulo: 'Nova recorrência',
        icone: Icons.add,
        onPressed: () => _nova(context, vm),
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.recorrencias.isEmpty
            ? const EstadoVazio(
                icone: Icons.event_repeat,
                titulo: 'Nenhuma recorrência cadastrada',
                mensagem:
                    'Cadastre o que se repete, como aluguel ou salário, e '
                    'confirme a cada vencimento.',
              )
            : _Lista(vm),
      ),
    );
  }

  Future<void> _nova(
    final BuildContext context,
    final RecorrenciasViewModel vm,
  ) async {
    await context.push<void>(Rotas.novaRecorrencia);
    await vm.ler();
  }
}

class _Lista extends StatelessWidget {
  const _Lista(this.vm);

  final RecorrenciasViewModel vm;

  @override
  Widget build(final BuildContext context) {
    final ativas = vm.ativas;
    final encerradas = vm.encerradas;
    final comSecoes = ativas.isNotEmpty && encerradas.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(Espacos.medio),
      children: [
        if (comSecoes) ..._cabecalho('Ativas', primeiro: true),
        ..._cartoes(context, ativas),
        if (comSecoes) ..._cabecalho('Encerradas', primeiro: false),
        ..._cartoes(context, encerradas),
      ],
    );
  }

  List<Widget> _cabecalho(
    final String titulo, {
    required final bool primeiro,
  }) => [
    if (!primeiro) const SizedBox(height: Espacos.grande),
    CabecalhoDeSecao(titulo: titulo),
    const SizedBox(height: Espacos.pequeno),
  ];

  List<Widget> _cartoes(
    final BuildContext context,
    final List<RecorrenciaComCategoria> itens,
  ) => [
    for (final (i, item) in itens.indexed) ...[
      if (i > 0) const SizedBox(height: Espacos.intermediario),
      _Cartao(
        item,
        ocupado: vm.encerrar.running,
        aoEncerrar: () => _encerrar(context, item),
      ),
    ],
  ];

  Future<void> _encerrar(
    final BuildContext context,
    final RecorrenciaComCategoria item,
  ) async {
    final confirmou = await mostrarConfirmacao(
      context,
      titulo: 'Encerrar a recorrência ${item.recorrencia.descricao}?',
      mensagem:
          'Ela deixa de gerar ocorrências. As pendências já geradas '
          'continuam.',
      rotuloConfirmar: 'Encerrar',
    );
    if (confirmou) await vm.encerrar.execute(item.recorrencia.id);
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao(this.item, {required this.ocupado, required this.aoEncerrar});

  final RecorrenciaComCategoria item;
  final bool ocupado;
  final VoidCallback aoEncerrar;

  @override
  Widget build(final BuildContext context) {
    final (:recorrencia, :categoria) = item;
    final ativa = recorrencia.ativa;
    return CartaoComAcoes(
      item: ItemDeLista(
        titulo: recorrencia.descricao,
        subtitulo: '${recorrencia.periodicidade.rotulo} · ${categoria.nome}',
        icone: categoria.tipo.icone,
        tom: ativa ? categoria.tipo.tom : Tom.neutro,
        fim: ValorComSinal(
          valor: recorrencia.valor,
          tipo: categoria.tipo,
          apagado: !ativa,
        ),
      ),
      detalhe: TextoSecundario(
        'Desde ${formatarData(recorrencia.dataInicio)}',
        icone: Icons.event_outlined,
      ),
      acoes: [
        if (ativa)
          TextButton(
            onPressed: ocupado ? null : aoEncerrar,
            child: const Text('Encerrar'),
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Espacos.intermediario),
            child: Etiqueta(texto: 'Encerrada'),
          ),
      ],
    );
  }
}
