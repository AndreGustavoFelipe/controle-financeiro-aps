import 'package:controle_financeiro/ui/core/barra_de_progresso.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

class LinhaDeProgresso extends StatelessWidget {
  const LinhaDeProgresso({
    required this.titulo,
    required this.percentual,
    required this.cor,
    required this.rotulo,
    this.corDoPercentual,
    this.destaque = false,
    this.espaco = Espacos.intermediario,
    super.key,
  });

  final Widget titulo;
  final Decimal? percentual;
  final Color cor;
  final String rotulo;
  final Color? corDoPercentual;
  final bool destaque;
  final double espaco;

  @override
  Widget build(final BuildContext context) {
    final percentual = this.percentual;
    final estilo = destaque
        ? context.tipografia.valorMedio
        : context.tipografia.valor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: titulo),
            if (percentual != null) ...[
              const SizedBox(width: Espacos.pequeno),
              Text(
                formatarPercentual(percentual),
                style: estilo.copyWith(
                  color:
                      corDoPercentual ??
                      Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: espaco),
        BarraDeProgresso(percentual: percentual, cor: cor, rotulo: rotulo),
      ],
    );
  }
}
