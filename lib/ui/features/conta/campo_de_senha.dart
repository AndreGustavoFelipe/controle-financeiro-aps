import 'package:material_ui/material_ui.dart';

class CampoDeSenha extends StatefulWidget {
  const CampoDeSenha({
    required this.aoMudar,
    required this.autofillHints,
    required this.textInputAction,
    this.aoEnviar,
    super.key,
  });

  final ValueChanged<String> aoMudar;
  final Iterable<String> autofillHints;
  final TextInputAction textInputAction;
  final VoidCallback? aoEnviar;

  @override
  State<CampoDeSenha> createState() => _CampoDeSenhaState();
}

class _CampoDeSenhaState extends State<CampoDeSenha> {
  bool _oculta = true;

  @override
  Widget build(final BuildContext context) {
    final aoEnviar = widget.aoEnviar;
    return TextField(
      onChanged: widget.aoMudar,
      onSubmitted: aoEnviar == null ? null : (_) => aoEnviar(),
      obscureText: _oculta,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      decoration: InputDecoration(
        suffixIcon: IconButton(
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          tooltip: _oculta ? 'Mostrar senha' : 'Ocultar senha',
          onPressed: () => setState(() => _oculta = !_oculta),
        ),
      ),
    );
  }
}
