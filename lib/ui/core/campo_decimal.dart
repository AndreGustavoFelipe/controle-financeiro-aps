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
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
    onChanged: (final texto) => aoMudar(lerDecimal(texto)),
  );
}
