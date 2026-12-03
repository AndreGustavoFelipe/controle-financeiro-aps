import 'package:controle_financeiro/ui/helper/raios.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';

class CampoDeData extends StatelessWidget {
  const CampoDeData({
    required this.data,
    required this.aoEscolher,
    this.abrirEm,
    this.textoVazio = '',
    this.aoLimpar,
    this.rotuloLimpar = 'Limpar',
    super.key,
  });

  final DateTime? data;
  final ValueChanged<DateTime> aoEscolher;
  final DateTime? abrirEm;
  final String textoVazio;
  final VoidCallback? aoLimpar;
  final String rotuloLimpar;

  @override
  Widget build(final BuildContext context) {
    final data = this.data;
    final inicial = data ?? abrirEm;
    final aoLimpar = this.aoLimpar;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: inicial == null ? null : () => _escolher(context, inicial),
        borderRadius: BorderRadius.circular(Raios.medio),
        child: InputDecorator(
          decoration: InputDecoration(
            suffixIcon: aoLimpar != null && data != null
                ? IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: rotuloLimpar,
                    onPressed: aoLimpar,
                  )
                : const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(
            data == null ? textoVazio : formatarData(data),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }

  Future<void> _escolher(
    final BuildContext context,
    final DateTime inicial,
  ) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) aoEscolher(escolhida);
  }
}
