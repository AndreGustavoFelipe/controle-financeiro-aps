import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/helper/espacos.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:material_ui/material_ui.dart';

class CampoRotulado extends StatelessWidget {
  const CampoRotulado({
    required this.rotulo,
    required this.child,
    this.pendencia,
    super.key,
  });

  final String rotulo;
  final Pendencia? pendencia;
  final Widget child;

  @override
  Widget build(final BuildContext context) {
    final pendencia = this.pendencia;
    final cor = pendencia == null
        ? null
        : pendencia.bloqueia
        ? context.cores.bloqueio
        : context.cores.aviso;
    final decoracao = InputDecorationTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacos.medio + Espacos.minimo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Fundidos, o leitor de tela anuncia o rótulo como o nome do campo.
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(rotulo, style: context.tipografia.rotuloCampo),
                const SizedBox(height: Espacos.pequeno),
                // Sempre embrulhado: trocar a árvore quando a pendência aparece
                // recriaria o campo e tiraria o foco de quem está digitando.
                InputDecorationTheme(
                  data: cor == null ? decoracao : _comBorda(decoracao, cor),
                  child: child,
                ),
              ],
            ),
          ),
          if (pendencia != null && cor != null)
            _Marca(pendencia: pendencia, cor: cor),
        ],
      ),
    );
  }

  static InputDecorationThemeData _comBorda(
    final InputDecorationThemeData base,
    final Color cor,
  ) {
    final borda = base.border ?? const OutlineInputBorder();
    return base.copyWith(
      enabledBorder: borda.copyWith(borderSide: BorderSide(color: cor)),
      focusedBorder: borda.copyWith(
        borderSide: BorderSide(color: cor, width: 2),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca({required this.pendencia, required this.cor});

  final Pendencia pendencia;
  final Color cor;

  @override
  Widget build(final BuildContext context) {
    final temAjuda =
        pendencia.explicacao != null || pendencia.solucoes.isNotEmpty;
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Espacos.minimo),
      child: Row(
        children: [
          Icon(
            pendencia.bloqueia
                ? Icons.error_outline
                : Icons.warning_amber_outlined,
            size: 16,
            color: cor,
          ),
          const SizedBox(width: Espacos.pequeno),
          Expanded(
            child: Text(
              pendencia.mensagem,
              style: textos.bodySmall?.copyWith(color: cor),
            ),
          ),
          if (temAjuda)
            IconButton(
              icon: Icon(Icons.help_outline, color: cor),
              tooltip: 'Entenda',
              onPressed: () => _mostrarAjuda(context),
            ),
        ],
      ),
    );
  }

  Future<void> _mostrarAjuda(final BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return showDialog<void>(
      context: context,
      builder: (final contexto) => AlertDialog(
        title: Text(pendencia.mensagem),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pendencia.explicacao case final explicacao?) Text(explicacao),
              if (pendencia.solucoes.isNotEmpty) ...[
                const SizedBox(height: Espacos.medio),
                Text('Possíveis soluções', style: textos.titleSmall),
                const SizedBox(height: Espacos.minimo),
                for (final solucao in pendencia.solucoes) Text('• $solucao'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }
}
