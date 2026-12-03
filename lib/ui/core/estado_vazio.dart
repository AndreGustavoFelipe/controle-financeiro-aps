import 'package:controle_financeiro/ui/core/icone_destacado.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    required this.icone,
    required this.titulo,
    this.mensagem,
    this.rotuloDaAcao,
    this.aoAgir,
    this.tom = Tom.marca,
    super.key,
  });

  final IconData icone;
  final String titulo;
  final String? mensagem;
  final String? rotuloDaAcao;
  final VoidCallback? aoAgir;
  final Tom tom;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final mensagem = this.mensagem;
    final rotuloDaAcao = this.rotuloDaAcao;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacos.grande),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconeDestacado(icone: icone, tom: tom, tamanho: 72),
            const SizedBox(height: Espacos.medio),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: context.tipografia.tituloDeSecao,
            ),
            if (mensagem != null) ...[
              const SizedBox(height: Espacos.pequeno),
              Text(
                mensagem,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (rotuloDaAcao != null && aoAgir != null) ...[
              const SizedBox(height: Espacos.grande),
              FilledButton.tonal(onPressed: aoAgir, child: Text(rotuloDaAcao)),
            ],
          ],
        ),
      ),
    );
  }
}
