import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Campo { nome, valor }

enum _Acao { salvar, excluir }

class _Formulario extends ChangeNotifier with DescarteSeguro, ComPendencias {
  _Formulario(this.lista);

  final List<Pendencia> lista;

  @override
  List<Pendencia> conferir() => lista;

  void recomecar() => esquecerTentativas();
}

void main() {
  test(
    'a oculta só aparece depois da tentativa, mas o botão já nasce apagado',
    () {
      final form = _Formulario([
        const Pendencia(
          campo: _Campo.nome,
          mensagem: 'Informe o nome',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
      ]);

      expect(form.pendenciaDe(_Campo.nome), isNull);
      expect(form.bloqueioDe(_Acao.salvar), isNotNull);

      form.tentar(_Acao.salvar);

      expect(form.pendenciaDe(_Campo.nome)?.bloqueia, isTrue);

      form.recomecar();

      expect(form.pendenciaDe(_Campo.nome), isNull);
    },
  );

  test('a que avisa é aviso antes da tentativa e bloqueio depois', () {
    final form = _Formulario([
      const Pendencia(
        campo: _Campo.valor,
        mensagem: 'Passa do limite',
        antesDaTentativa: AntesDaTentativa.avisa,
      ),
    ]);

    expect(form.pendenciaDe(_Campo.valor)?.bloqueia, isFalse);

    form.tentar(_Acao.salvar);

    expect(form.pendenciaDe(_Campo.valor)?.bloqueia, isTrue);
  });

  test('a tentativa de outra ação não revela a oculta de uma ação só', () {
    final form = _Formulario([
      const Pendencia(
        campo: _Campo.nome,
        mensagem: 'Informe o nome',
        antesDaTentativa: AntesDaTentativa.oculta,
        acoes: {_Acao.excluir},
      ),
    ]);

    form.tentar(_Acao.salvar);
    expect(form.pendenciaDe(_Campo.nome), isNull);

    form.tentar(_Acao.excluir);
    expect(form.pendenciaDe(_Campo.nome), isNotNull);
  });

  test('primeiroBloqueio respeita as ações e ignora o aviso', () {
    const soExcluir = Pendencia(
      campo: _Campo.nome,
      mensagem: 'Em uso',
      acoes: {_Acao.excluir},
    );
    const aviso = Pendencia(
      campo: _Campo.valor,
      mensagem: 'Perto do limite',
      bloqueia: false,
    );
    const todas = Pendencia(campo: _Campo.valor, mensagem: 'Informe o valor');

    expect(primeiroBloqueio([soExcluir, aviso], _Acao.salvar), isNull);
    expect(
      primeiroBloqueio([soExcluir, aviso], _Acao.excluir),
      same(soExcluir),
    );
    expect(
      primeiroBloqueio([aviso, soExcluir, todas], _Acao.salvar),
      same(todas),
    );
  });

  test('pendenciaDe prefere a que bloqueia no mesmo campo', () {
    const aviso = Pendencia(
      campo: _Campo.valor,
      mensagem: 'Perto do limite',
      bloqueia: false,
    );
    const bloqueio = Pendencia(campo: _Campo.valor, mensagem: 'Valor inválido');
    final form = _Formulario([aviso, bloqueio]);

    expect(form.pendenciaDe(_Campo.valor), same(bloqueio));
  });
}
