import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDaCategoria implements FalhaComMensagem {
  const FalhaDaCategoria(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDaCategoria: $mensagemAmigavel';
}
