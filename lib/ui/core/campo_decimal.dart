import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CampoDecimal extends StatelessWidget {
  const CampoDecimal({
    required this.controller,
    required this.aoMudar,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<Decimal?> aoMudar;

  @override
  Widget build(final BuildContext context) => TextField(
    controller: controller,
    // O prefixText some com o campo vazio e sem foco; como ícone, o símbolo
    // da moeda fica sempre à vista.
    decoration: InputDecoration(
      hintText: '0,00',
      prefixIcon: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: Espacos.medio,
          end: Espacos.minimo,
        ),
        child: Text(
          'R\$',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(),
    ),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
    onChanged: (final texto) => aoMudar(lerDecimal(texto)),
  );
}
