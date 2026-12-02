import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDaRecorrencia implements FalhaComMensagem {
  const FalhaDaRecorrencia(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDaRecorrencia: $mensagemAmigavel';
}
