import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum CampoOcorrencia { valor }

enum AcaoOcorrencia { confirmar }

class PendenciasViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  PendenciasViewModel({required final RecorrenciaService servico})
    : _servico = servico {
    confirmar = ligar(Command0<bool>(_confirmar));
    ignorar = ligar(Command0<void>(_ignorar));
  }

  final RecorrenciaService _servico;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> confirmar;
  late final Command0<void> ignorar;

  List<OcorrenciaComRecorrencia> _pendentes = const [];
  List<OcorrenciaComRecorrencia> get pendentes => _pendentes;
  bool _pronto = false;
  bool get pronto => _pronto;

  OcorrenciaComRecorrencia? _escolhida;
  Decimal? _valor;
  Decimal? get valor => _valor;
  bool _valorVazio = false;
  DateTime? _data;
  DateTime? get data => _data;

  String _mensagemDeSucesso = '';
  String get mensagemDeSucesso => _mensagemDeSucesso;

  void escolher(final OcorrenciaComRecorrencia pendente) {
    _escolhida = pendente;
    _valor = pendente.recorrencia.valor;
    _valorVazio = false;
    _data = pendente.ocorrencia.dataPrevista;
    esquecerTentativas();
    notifyListeners();
  }

  void alterarValor(final Decimal? valor, {required final bool vazio}) {
    _valor = vazio ? null : valor;
    _valorVazio = vazio;
    notifyListeners();
  }

  void alterarData(final DateTime valor) {
    _data = DateTime(valor.year, valor.month, valor.day);
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final pendentes = await _servico.pendentes();
    if (descartado) return;
    _pendentes = pendentes;
    _pronto = true;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() => [
    if (_escolhida != null)
      ?pendenciaDoValor(CampoOcorrencia.valor, _valor, vazio: _valorVazio),
  ];

  Future<Result<bool>> _confirmar() async {
    final escolhida = _escolhida;
    if (escolhida == null) return const Result.ok(false);
    if (tentar(AcaoOcorrencia.confirmar) != null) {
      return const Result.ok(false);
    }
    try {
      final alertas = await _servico.confirmar(
        escolhida.ocorrencia.id,
        valor: _valor!,
        data: _data!,
      );
      _mensagemDeSucesso = mensagemComAlertas(
        'Ocorrência confirmada.',
        alertas,
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    _escolhida = null;
    await ler();
    return const Result.ok(true);
  }

  Future<Result<void>> _ignorar() async {
    final escolhida = _escolhida;
    if (escolhida == null) return const Result.ok(null);
    try {
      await _servico.ignorar(escolhida.ocorrencia.id);
    } on Exception catch (e) {
      return Result.error(e);
    }
    _escolhida = null;
    await ler();
    return const Result.ok(null);
  }
}
