import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum CampoLimites { limite }

enum AcaoLimites { salvar }

// O texto que não vira número também chega nulo; "vazio" separa o campo
// apagado (sem limite) do valor digitado errado.
typedef _Campo = ({Decimal? valor, bool vazio});

class LimitesViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  LimitesViewModel({
    required final OrcamentoService servico,
    final DateTime? competencia,
    final DateTime Function()? agora,
  }) : _servico = servico,
       competencia = _mes(competencia ?? (agora ?? DateTime.now)()) {
    salvar = ligar(Command0<bool>(_salvar));
  }

  final OrcamentoService _servico;
  final DateTime competencia;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  List<LimiteDaCategoria> _categorias = const [];
  List<LimiteDaCategoria> get categorias => _categorias;
  final Map<int, _Campo> _campos = {};
  bool _pronto = false;
  bool get pronto => _pronto;

  String _mensagemDeSucesso = '';
  String get mensagemDeSucesso => _mensagemDeSucesso;

  Decimal get total => _campos.values
      .map((final campo) => campo.valor)
      .nonNulls
      .fold(Decimal.zero, (final soma, final valor) => soma + valor);

  void alterarLimite(
    final int categoriaId,
    final Decimal? valor, {
    required final bool vazio,
  }) {
    _campos[categoriaId] = (valor: vazio ? null : valor, vazio: vazio);
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final categorias = await _servico.limitesParaDefinir(competencia);
    if (descartado) return;
    _categorias = categorias;
    _campos
      ..clear()
      ..addAll({
        for (final (:categoria, :limite) in categorias)
          categoria.id: (valor: limite, vazio: limite == null),
      });
    _pronto = true;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() => [
    for (final MapEntry(key: categoriaId, value: campo) in _campos.entries)
      ?_pendenciaDo(categoriaId, campo),
  ];

  Pendencia? _pendenciaDo(final int categoriaId, final _Campo campo) {
    if (campo.vazio) return null;
    final valor = campo.valor;
    if (valor == null) {
      return Pendencia(
        campo: CampoLimites.limite,
        id: categoriaId,
        mensagem: 'Valor inválido',
        explicacao:
            'Use só números e vírgula, com no máximo 2 casas decimais, '
            'como 1.234,56.',
        solucoes: const [
          'Confira os dígitos e a vírgula',
          'Apague o valor para ficar sem limite',
        ],
      );
    }
    return switch (problemaDoValor(valor)) {
      ProblemaDoValor.naoPositivo => Pendencia(
        campo: CampoLimites.limite,
        id: categoriaId,
        mensagem: 'Informe um valor maior que zero',
        solucoes: const ['Apague o valor para ficar sem limite'],
      ),
      ProblemaDoValor.casasDemais => Pendencia(
        campo: CampoLimites.limite,
        id: categoriaId,
        mensagem: 'Use no máximo 2 casas decimais',
        solucoes: const ['Arredonde para os centavos'],
      ),
      ProblemaDoValor.acimaDoMaximo => Pendencia(
        campo: CampoLimites.limite,
        id: categoriaId,
        mensagem: 'Valor acima do máximo',
        explicacao: 'O maior valor aceito é ${formatarMoeda(valorMaximo)}.',
        solucoes: const ['Confira os dígitos do valor'],
      ),
      null => null,
    };
  }

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoLimites.salvar) != null) return const Result.ok(false);
    try {
      final alertas = await _servico.definirLimites(competencia, {
        for (final MapEntry(key: categoriaId, value: campo) in _campos.entries)
          categoriaId: campo.valor,
      });
      _mensagemDeSucesso = mensagemComAlertas('Limites salvos.', alertas);
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }

  static DateTime _mes(final DateTime data) => DateTime(data.year, data.month);
}
