import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/features/recorrencias/nova_recorrencia_view_model.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum CampoMeta { titulo, valorAlvo }

enum AcaoMeta { salvar }

class NovaMetaViewModel extends ChangeNotifier
    with DescarteSeguro, ComPendencias {
  NovaMetaViewModel({
    required final MetaService servico,
    final DateTime Function()? agora,
  }) : _servico = servico,
       _agora = agora ?? DateTime.now {
    salvar = ligar(Command0<bool>(_salvar));
  }

  static const tamanhoMaximoDoTitulo = MetaService.tamanhoMaximoDoTitulo;

  final MetaService _servico;
  final DateTime Function() _agora;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  String _titulo = '';
  Decimal? _valorAlvo;
  bool _valorVazio = true;
  DateTime? _prazo;
  DateTime? get prazo => _prazo;

  DateTime get dataDoCalendario {
    final agora = _agora();
    return _prazo ?? DateTime(agora.year, agora.month, agora.day);
  }

  void alterarTitulo(final String valor) {
    _titulo = valor;
    notifyListeners();
  }

  void alterarValorAlvo(final Decimal? valor, {required final bool vazio}) {
    _valorAlvo = vazio ? null : valor;
    _valorVazio = vazio;
    notifyListeners();
  }

  void alterarPrazo(final DateTime? valor) {
    _prazo = valor == null
        ? null
        : DateTime(valor.year, valor.month, valor.day);
    notifyListeners();
  }

  @override
  List<Pendencia> conferir() {
    final titulo = _titulo.trim();
    return [
      if (titulo.isEmpty)
        const Pendencia(
          campo: CampoMeta.titulo,
          mensagem: 'Informe o título',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (titulo.length > tamanhoMaximoDoTitulo)
        Pendencia(
          campo: CampoMeta.titulo,
          mensagem: 'Título longo demais',
          explicacao:
              'O título tem ${titulo.length} caracteres; o máximo é '
              '$tamanhoMaximoDoTitulo.',
          solucoes: const ['Resuma o título'],
        ),
      ?pendenciaDoValor(CampoMeta.valorAlvo, _valorAlvo, vazio: _valorVazio),
    ];
  }

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoMeta.salvar) != null) return const Result.ok(false);
    try {
      await _servico.criar(
        titulo: _titulo,
        valorAlvo: _valorAlvo!,
        prazo: _prazo,
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
