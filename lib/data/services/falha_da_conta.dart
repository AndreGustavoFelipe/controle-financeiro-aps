import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDaConta implements FalhaComMensagem {
  const FalhaDaConta(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDaConta: $mensagemAmigavel';
}
