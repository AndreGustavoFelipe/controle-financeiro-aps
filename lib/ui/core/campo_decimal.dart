import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CampoDecimal extends StatelessWidget {
  const CampoDecimal({
    required this.controller,
    required this.aoMudar,
    this.destaque = false,
    this.autofocus = false,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<Decimal?> aoMudar;
  final bool destaque;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(final BuildContext context) {
    final tema = Theme.of(context);
    final texto = destaque
        ? context.tipografia.valorMedio
        : tema.textTheme.bodyLarge;
    final campo = TextField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: textInputAction,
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
            style: texto?.copyWith(color: tema.colorScheme.onSurfaceVariant),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
      onChanged: (final texto) => aoMudar(lerDecimal(texto)),
    );
    if (!destaque) return campo;
    // O TextField tira do bodyLarge o estilo do texto e da dica; trocá-lo aqui
    // deixa os dois no tamanho do valor.
    return Theme(
      data: tema.copyWith(textTheme: tema.textTheme.copyWith(bodyLarge: texto)),
      child: campo,
    );
  }
}
