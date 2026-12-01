import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDoOrcamento implements FalhaComMensagem {
  const FalhaDoOrcamento(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDoOrcamento: $mensagemAmigavel';
}
