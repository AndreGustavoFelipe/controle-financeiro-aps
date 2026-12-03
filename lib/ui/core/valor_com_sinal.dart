import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/seletor_de_tipo.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

class ValorComSinal extends StatelessWidget {
  const ValorComSinal({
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
    final texto = switch (tipo) {
      TipoLancamento.receita => '+${formatarMoeda(valor)}',
      TipoLancamento.despesa => formatarMoeda(-valor),
    };
    final cor = apagado
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : context.tom(tipo.tom).frente;
    return Text(texto, style: context.tipografia.valor.copyWith(color: cor));
  }
}
