import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/meta_dao.dart';
import 'package:controle_financeiro/data/services/falha_da_meta.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/model/progresso_meta.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

typedef MetaComProgresso = ({
  MetaFinanceira meta,
  Decimal acumulado,
  Decimal percentual,
});

typedef DetalheDaMeta = ({
  MetaFinanceira meta,
  Decimal acumulado,
  Decimal percentual,
  List<AporteMeta> aportes,
});

class MetaService {
  MetaService({required final MetaDao dao, required final SessaoService sessao})
    : _dao = dao,
      _sessao = sessao;

  static const tamanhoMaximoDoTitulo = 100;

  final MetaDao _dao;
  final SessaoService _sessao;

  Future<int> criar({
    required final String titulo,
    required final Decimal valorAlvo,
    final DateTime? prazo,
  }) async {
    _validarValor(valorAlvo);
    final texto = titulo.trim();
    if (texto.isEmpty) throw const FalhaDaMeta('Informe o título');
    if (texto.length > tamanhoMaximoDoTitulo) {
      throw const FalhaDaMeta('Título longo demais');
    }
    return _dao.inserir(
      MetasFinanceirasCompanion.insert(
        usuarioId: _sessao.usuarioId,
        titulo: texto,
        valorAlvo: valorAlvo,
        prazo: Value(prazo == null ? null : _dia(prazo)),
      ),
    );
  }

  /// O aporte fica só na meta: não vira lançamento nem mexe no saldo.
  Future<void> registrarAporte(
    final int metaId, {
    required final Decimal valor,
    required final DateTime data,
  }) async {
    _validarValor(valor);
    await _daMeta(metaId);
    await _dao.inserirAporte(
      AportesMetaCompanion.insert(
        metaId: metaId,
        valor: valor,
        dataAporte: _dia(data),
      ),
    );
  }

  Future<List<MetaComProgresso>> listar() async => [
    for (final meta in await _dao.listar(_sessao.usuarioId))
      _comProgresso(meta, await _dao.aportes(meta.id)),
  ];

  Future<DetalheDaMeta> detalhe(final int metaId) async {
    final meta = await _daMeta(metaId);
    final aportes = await _dao.aportes(meta.id);
    final (:acumulado, :percentual, meta: _) = _comProgresso(meta, aportes);
    return (
      meta: meta,
      acumulado: acumulado,
      percentual: percentual,
      aportes: aportes,
    );
  }

  Future<MetaFinanceira> _daMeta(final int metaId) async =>
      await _dao.porId(metaId, _sessao.usuarioId) ??
      (throw const FalhaDaMeta('Meta não encontrada'));

  static MetaComProgresso _comProgresso(
    final MetaFinanceira meta,
    final List<AporteMeta> aportes,
  ) {
    final acumulado = aportes.fold<Decimal>(
      Decimal.zero,
      (final soma, final a) => soma + a.valor,
    );
    return (
      meta: meta,
      acumulado: acumulado,
      percentual: progressoDaMeta(acumulado, meta.valorAlvo),
    );
  }

  void _validarValor(final Decimal valor) {
    switch (problemaDoValor(valor)) {
      case ProblemaDoValor.naoPositivo:
        throw const FalhaDaMeta('Informe um valor maior que zero');
      case ProblemaDoValor.casasDemais:
        throw const FalhaDaMeta('Use no máximo 2 casas decimais');
      case ProblemaDoValor.acimaDoMaximo:
        throw const FalhaDaMeta('Valor acima do máximo permitido');
      case null:
    }
  }

  static DateTime _dia(final DateTime data) =>
      DateTime(data.year, data.month, data.day);
}
