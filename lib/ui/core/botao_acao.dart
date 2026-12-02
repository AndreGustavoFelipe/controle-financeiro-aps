import 'dart:async';

import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/core/campo_rotulado.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:material_ui/material_ui.dart';

class BotaoAcao extends StatelessWidget {
  const BotaoAcao({
    required this.rotulo,
    required this.onPressed,
    this.ocupado = false,
    this.bloqueio,
    this.aoBloqueado,
    super.key,
  });

  final String rotulo;
  final VoidCallback? onPressed;
  final bool ocupado;
  final Pendencia? bloqueio;
  final VoidCallback? aoBloqueado;

  @override
  Widget build(final BuildContext context) {
    final bloqueio = this.bloqueio;
    final esquema = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: ocupado
          ? null
          : bloqueio != null
          ? () => _tocarApagado(context, bloqueio)
          : onPressed,
      // Apagado mas tocável: o toque mostra o que falta em vez de não fazer nada.
      // Sem a transparência do desabilitado: o botão continua ativo e o texto
      // precisa do contraste de 4,5:1.
      style: bloqueio == null
          ? null
          : FilledButton.styleFrom(
              backgroundColor: esquema.surfaceContainerHighest,
              foregroundColor: esquema.onSurfaceVariant,
            ),
      child: ocupado
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: Espacos.pequeno),
                Flexible(child: Text(rotulo)),
              ],
            )
          : Text(rotulo),
    );
  }

  void _tocarApagado(final BuildContext context, final Pendencia alvo) {
    aoBloqueado?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final campo = _campoDa(context, alvo);
      if (campo == null) return;
      unawaited(
        Scrollable.ensureVisible(
          campo,
          alignment: 0.2,
          duration: const Duration(milliseconds: 300),
        ),
      );
    });
  }

  static BuildContext? _campoDa(
    final BuildContext origem,
    final Pendencia alvo,
  ) {
    final tela = Scaffold.maybeOf(origem)?.context;
    if (tela == null) return null;
    BuildContext? achado;
    void visitar(final Element elemento) {
      if (achado != null) return;
      final widget = elemento.widget;
      if (widget is CampoRotulado &&
          widget.pendencia?.campo == alvo.campo &&
          widget.pendencia?.id == alvo.id) {
        achado = elemento;
        return;
      }
      elemento.visitChildren(visitar);
    }

    tela.visitChildElements(visitar);
    return achado;
  }
}
