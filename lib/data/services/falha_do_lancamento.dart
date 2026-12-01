import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDoLancamento implements FalhaComMensagem {
  const FalhaDoLancamento(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDoLancamento: $mensagemAmigavel';
}
