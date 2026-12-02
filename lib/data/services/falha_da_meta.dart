import 'package:controle_financeiro/utils/mensagem_erro.dart';

class FalhaDaMeta implements FalhaComMensagem {
  const FalhaDaMeta(this.mensagemAmigavel);

  @override
  final String mensagemAmigavel;

  @override
  String toString() => 'FalhaDaMeta: $mensagemAmigavel';
}
