import 'dart:async';

import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o segundo toque enquanto roda não executa de novo', () async {
    final liberar = Completer<Result<int>>();
    var chamadas = 0;
    final comando = Command0<int>(() {
      chamadas++;
      return liberar.future;
    });

    final primeiro = comando.execute();
    expect(comando.running, isTrue);
    await comando.execute();
    liberar.complete(const Result.ok(7));
    await primeiro;

    expect(chamadas, 1);
    expect(comando.running, isFalse);
    expect((comando.result! as Ok<int>).value, 7);
  });

  test('a Exception que escapa da ação vira Result.error', () async {
    final falha = Exception('sem espaço');
    final comando = Command1<int, int>((final _) async => throw falha);

    await comando.execute(1);

    expect(comando.error, isTrue);
    expect((comando.result! as Error<int>).error, same(falha));
  });

  test('o Error do Dart vira FalhaInesperada com a causa', () async {
    final comando = Command0<int>(() async => throw StateError('quebrou'));

    await comando.execute();

    final erro = (comando.result! as Error<int>).error;
    expect(erro, isA<FalhaInesperada>());
    expect((erro as FalhaInesperada).causa, isA<StateError>());
  });

  test('clearResult apaga o resultado consumido', () async {
    final comando = Command0<int>(() async => const Result.ok(1));
    await comando.execute();
    expect(comando.completed, isTrue);

    comando.clearResult();

    expect(comando.result, isNull);
  });
}
