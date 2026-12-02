import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/data/services/falha_da_recorrencia.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/datas_previstas.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

class RecorrenciaService {
  RecorrenciaService({
    required final RecorrenciaDao recorrencias,
    required final OcorrenciaDao ocorrencias,
    required final LancamentoDao lancamentos,
    required final CategoriaDao categorias,
    required final OrcamentoService orcamento,
    required final AppDatabase db,
    required final SessaoService sessao,
    final DateTime Function()? agora,
  }) : _recorrencias = recorrencias,
       _ocorrencias = ocorrencias,
       _lancamentos = lancamentos,
       _categorias = categorias,
       _orcamento = orcamento,
       _db = db,
       _sessao = sessao,
       _agora = agora ?? DateTime.now;

  static const tamanhoMaximoDaDescricao = 140;

  final RecorrenciaDao _recorrencias;
  final OcorrenciaDao _ocorrencias;
  final LancamentoDao _lancamentos;
  final CategoriaDao _categorias;
  final OrcamentoService _orcamento;
  final AppDatabase _db;
  final SessaoService _sessao;
  final DateTime Function() _agora;

  Future<Map<TipoLancamento, List<Categoria>>> categoriasAtivas() async {
    final usuarioId = _sessao.usuarioId;
    return {
      for (final tipo in TipoLancamento.values)
        tipo: await _categorias.listar(
          usuarioId,
          tipo: tipo,
          apenasAtivas: true,
        ),
    };
  }

  Future<List<RecorrenciaComCategoria>> listar() =>
      _recorrencias.listar(_sessao.usuarioId);

  Future<int> cadastrar({
    required final TipoLancamento tipo,
    required final int categoriaId,
    required final String descricao,
    required final Decimal valor,
    required final Periodicidade periodicidade,
    required final DateTime dataInicio,
  }) async {
    _validarValor(valor);
    final texto = descricao.trim();
    if (texto.isEmpty) throw const FalhaDaRecorrencia('Informe a descrição');
    if (texto.length > tamanhoMaximoDaDescricao) {
      throw const FalhaDaRecorrencia('Descrição longa demais');
    }
    final usuarioId = _sessao.usuarioId;
    return _db.transaction(() async {
      final categoria = await _categorias.porId(categoriaId, usuarioId);
      if (categoria == null) {
        throw const FalhaDaRecorrencia('Categoria não encontrada');
      }
      if (!categoria.ativa) {
        throw const FalhaDaRecorrencia('Esta categoria está desativada');
      }
      if (categoria.tipo != tipo) {
        throw FalhaDaRecorrencia(
          'Escolha uma categoria de ${tipo.rotulo.toLowerCase()}',
        );
      }
      return _recorrencias.inserir(
        RecorrenciasCompanion.insert(
          usuarioId: usuarioId,
          categoriaId: categoriaId,
          descricao: texto,
          valor: valor,
          periodicidade: periodicidade,
          dataInicio: _dia(dataInicio),
        ),
      );
    });
  }

  /// As pendências já geradas continuam.
  Future<void> encerrar(final int id) async {
    final alteradas = await _recorrencias.encerrar(id, _sessao.usuarioId);
    if (alteradas == 0) {
      throw const FalhaDaRecorrencia('Recorrência não encontrada');
    }
  }

  /// Gera o que falta até hoje das recorrências ativas e devolve as pendentes.
  Future<List<OcorrenciaComRecorrencia>> pendentes() {
    final usuarioId = _sessao.usuarioId;
    final hoje = _agora();
    return _db.transaction(() async {
      for (final recorrencia in await _recorrencias.ativas(usuarioId)) {
        for (final data in datasPrevistas(
          recorrencia.dataInicio,
          recorrencia.periodicidade,
          hoje,
        )) {
          await _ocorrencias.inserirSeNaoExiste(recorrencia.id, data);
        }
      }
      return _ocorrencias.pendentes(usuarioId);
    });
  }

  /// Devolve os alertas novos do mês do lançamento gerado.
  Future<List<AlertaDoMes>> confirmar(
    final int ocorrenciaId, {
    required final Decimal valor,
    required final DateTime data,
  }) async {
    _validarValor(valor);
    final usuarioId = _sessao.usuarioId;
    return _db.transaction(() async {
      final (:ocorrencia, :recorrencia, :categoria) = await _pendente(
        ocorrenciaId,
        usuarioId,
      );
      final lancamentoId = await _lancamentos.inserir(
        LancamentosCompanion.insert(
          usuarioId: usuarioId,
          categoriaId: recorrencia.categoriaId,
          valor: valor,
          dataLancamento: _dia(data),
          descricao: Value(recorrencia.descricao),
        ),
      );
      await _ocorrencias.marcar(
        ocorrencia.id,
        StatusOcorrencia.confirmada,
        lancamentoId: lancamentoId,
      );
      return categoria.tipo == TipoLancamento.despesa
          ? _orcamento.verificarLimites(data)
          : const <AlertaDoMes>[];
    });
  }

  Future<void> ignorar(final int ocorrenciaId) async {
    final usuarioId = _sessao.usuarioId;
    await _db.transaction(() async {
      final pendente = await _pendente(ocorrenciaId, usuarioId);
      await _ocorrencias.marcar(
        pendente.ocorrencia.id,
        StatusOcorrencia.ignorada,
      );
    });
  }

  Future<OcorrenciaComRecorrencia> _pendente(
    final int ocorrenciaId,
    final int usuarioId,
  ) async {
    final encontrada = await _ocorrencias.porId(ocorrenciaId, usuarioId);
    if (encontrada == null) {
      throw const FalhaDaRecorrencia('Ocorrência não encontrada');
    }
    if (encontrada.ocorrencia.status != StatusOcorrencia.pendente) {
      throw const FalhaDaRecorrencia('Esta ocorrência já foi tratada');
    }
    return encontrada;
  }

  void _validarValor(final Decimal valor) {
    switch (problemaDoValor(valor)) {
      case ProblemaDoValor.naoPositivo:
        throw const FalhaDaRecorrencia('Informe um valor maior que zero');
      case ProblemaDoValor.casasDemais:
        throw const FalhaDaRecorrencia('Use no máximo 2 casas decimais');
      case ProblemaDoValor.acimaDoMaximo:
        throw const FalhaDaRecorrencia('Valor acima do máximo permitido');
      case null:
    }
  }

  static DateTime _dia(final DateTime data) =>
      DateTime(data.year, data.month, data.day);
}
