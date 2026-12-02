import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/domain/model/progresso_meta.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum CampoAporte { valor }

enum AcaoAporte { registrar }

class MetaViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  MetaViewModel({
    required final MetaService servico,
    required final int id,
    final DateTime Function()? agora,
  }) : _servico = servico,
       _id = id,
       _agora = agora ?? DateTime.now {
    _data = _hoje();
    registrarAporte = ligar(Command0<bool>(_registrarAporte));
  }

  final MetaService _servico;
  final int _id;
  final DateTime Function() _agora;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> registrarAporte;

  DetalheDaMeta? _detalhe;
  MetaFinanceira? get meta => _detalhe?.meta;
  Decimal get acumulado => _detalhe?.acumulado ?? Decimal.zero;
  Decimal get percentual => _detalhe?.percentual ?? Decimal.zero;
  List<AporteMeta> get aportes => _detalhe?.aportes ?? const [];
  Decimal get falta => switch (_detalhe) {
    final d? => faltaParaMeta(d.acumulado, d.meta.valorAlvo),
    null => Decimal.zero,
  };
  bool get pronto => _detalhe != null;

  Decimal? _valor;
  bool _valorVazio = true;
  late DateTime _data;
  DateTime get data => _data;

  void novoAporte() {
    _valor = null;
    _valorVazio = true;
    _data = _hoje();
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
    final detalhe = await _servico.detalhe(_id);
    if (descartado) return;
    _detalhe = detalhe;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() => [
    ?pendenciaDoValor(CampoAporte.valor, _valor, vazio: _valorVazio),
  ];

  Future<Result<bool>> _registrarAporte() async {
    if (tentar(AcaoAporte.registrar) != null) return const Result.ok(false);
    try {
      await _servico.registrarAporte(_id, valor: _valor!, data: _data);
    } on Exception catch (e) {
      return Result.error(e);
    }
    novoAporte();
    await ler();
    return const Result.ok(true);
  }

  DateTime _hoje() {
    final agora = _agora();
    return DateTime(agora.year, agora.month, agora.day);
  }
}
