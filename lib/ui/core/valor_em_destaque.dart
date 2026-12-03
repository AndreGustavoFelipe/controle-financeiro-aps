import 'package:controle_financeiro/ui/core/icone_destacado.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';

enum TamanhoDoValor { grande, medio }

class ValorEmDestaque extends StatelessWidget {
  const ValorEmDestaque({
    required this.rotulo,
    required this.valor,
    this.tamanho = TamanhoDoValor.grande,
    this.tom,
    this.icone,
    super.key,
  });

  final String rotulo;
  final Decimal valor;
  final TamanhoDoValor tamanho;
  final Tom? tom;
  final IconData? icone;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final tom = this.tom;
    final icone = this.icone;
    final estilo = switch (tamanho) {
      TamanhoDoValor.grande => context.tipografia.valorGrande,
      TamanhoDoValor.medio => context.tipografia.valorMedio,
    };
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icone != null) ...[
                IconeDestacado(
                  icone: icone,
                  tom: tom ?? Tom.neutro,
                  tamanho: 28,
                ),
                const SizedBox(width: Espacos.pequeno),
              ],
              Flexible(
                child: Text(
                  rotulo,
                  style: tema.textTheme.labelLarge?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacos.minimo),
          // Encolhe em vez de quebrar: o valor em duas linhas não se lê.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              formatarMoeda(valor),
              style: tom == null
                  ? estilo
                  : estilo.copyWith(color: context.tom(tom).frente),
            ),
          ),
        ],
      ),
    );
  }
}
