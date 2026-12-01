import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmailEmUso implements FalhaComMensagem {
  @override
  String get mensagemAmigavel => 'Este e-mail já tem conta.';
}

void main() {
  test('a FalhaComMensagem mostra a própria frase', () {
    expect(mensagemDeErro(_EmailEmUso()), 'Este e-mail já tem conta.');
  });

  test('a Exception simples mostra só o texto', () {
    expect(mensagemDeErro(Exception('Sem conexão')), 'Sem conexão');
  });

  test('o resto vira a frase genérica', () {
    const generica = 'Não foi possível concluir. Tente novamente.';
    expect(mensagemDeErro(StateError('x')), generica);
    expect(mensagemDeErro(const FalhaInesperada('x')), generica);
  });
}
