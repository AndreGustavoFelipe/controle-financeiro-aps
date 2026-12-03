import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

class CampoDeValorEmDestaque extends StatelessWidget {
  const CampoDeValorEmDestaque({
    required this.controller,
    required this.aoMudar,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<Decimal?> aoMudar;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    // O CampoDecimal desenha o texto, a dica e o "R$" no bodyLarge; trocá-lo
    // aqui deixa os três no tamanho do valor sem mexer no componente.
    return Theme(
      data: tema.copyWith(
        textTheme: tema.textTheme.copyWith(
          bodyLarge: context.tipografia.valorMedio,
        ),
      ),
      child: CampoDecimal(controller: controller, aoMudar: aoMudar),
    );
  }
}

class ChipsDeCategoria extends StatelessWidget {
  const ChipsDeCategoria({
    required this.categorias,
    required this.escolhida,
    required this.aoEscolher,
    super.key,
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

class CartaoComAcoes extends StatelessWidget {
  const CartaoComAcoes({required this.item, required this.acoes, super.key});

  final Widget item;
  final List<Widget> acoes;

  @override
  Widget build(final BuildContext context) => CartaoSecao(
    preenchimento: const EdgeInsets.symmetric(vertical: Espacos.pequeno),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        item,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Espacos.medio),
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Espacos.pequeno,
            runSpacing: Espacos.minimo,
            children: acoes,
          ),
        ),
      ],
    ),
  );
}

class ValorDoTipo extends StatelessWidget {
  const ValorDoTipo({
    required this.valor,
    required this.tipo,
    this.apagado = false,
    super.key,
  });

  final Decimal valor;
  final TipoLancamento tipo;
  final bool apagado;

  @override
  Widget build(final BuildContext context) {
    final texto = tipo == TipoLancamento.receita
        ? '+${formatarMoeda(valor)}'
        : formatarMoeda(-valor);
    final cor = apagado
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : context.tom(tipo.tom).frente;
    return Text(texto, style: context.tipografia.valor.copyWith(color: cor));
  }
}
