import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/falha_do_lancamento.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

typedef LancamentoRegistrado = ({int id, List<AlertaDoMes> alertas});

class LancamentoService {
  LancamentoService({
    required final LancamentoDao lancamentos,
    required final CategoriaDao categorias,
    required final AppDatabase db,
    required final SessaoService sessao,
    required final OrcamentoService orcamento,
  }) : _lancamentos = lancamentos,
       _categorias = categorias,
       _db = db,
       _sessao = sessao,
       _orcamento = orcamento;

  static const tamanhoMaximoDaDescricao = 140;

  final LancamentoDao _lancamentos;
  final CategoriaDao _categorias;
  final AppDatabase _db;
  final SessaoService _sessao;
  final OrcamentoService _orcamento;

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

  /// Inclusive as desativadas, para filtrar o histórico antigo.
  Future<List<Categoria>> todasAsCategorias() =>
      _categorias.listar(_sessao.usuarioId);

  Future<List<LancamentoComCategoria>> historico({
    final DateTime? de,
    final DateTime? ate,
    final int? categoriaId,
  }) => _lancamentos.listar(
    _sessao.usuarioId,
    de: de,
    ate: ate,
    categoriaId: categoriaId,
  );

  Future<LancamentoComCategoria> lancamento(final int id) =>
      _existente(id, _sessao.usuarioId);

  Future<LancamentoRegistrado> registrar({
    required final TipoLancamento tipo,
    required final int categoriaId,
    required final Decimal valor,
    required final DateTime data,
    final String? descricao,
  }) async {
    final texto = _validar(valor, descricao);
    final usuarioId = _sessao.usuarioId;
    return _db.transaction(() async {
      await _conferirCategoria(categoriaId, usuarioId, tipo);
      final id = await _lancamentos.inserir(
        LancamentosCompanion.insert(
          usuarioId: usuarioId,
          categoriaId: categoriaId,
          valor: valor,
          dataLancamento: DateTime(data.year, data.month, data.day),
          descricao: Value(texto.isEmpty ? null : texto),
        ),
      );
      final alertas = tipo == TipoLancamento.despesa
          ? await _orcamento.verificarLimites(data)
          : const <AlertaDoMes>[];
      return (id: id, alertas: alertas);
    });
  }

  /// Devolve os alertas novos dos meses afetados (o de antes e o de agora).
  Future<List<AlertaDoMes>> editar(
    final int id, {
    required final TipoLancamento tipo,
    required final int categoriaId,
    required final Decimal valor,
    required final DateTime data,
    final String? descricao,
  }) async {
    final texto = _validar(valor, descricao);
    final usuarioId = _sessao.usuarioId;
    return _db.transaction(() async {
      final (:lancamento, categoria: anterior) = await _existente(
        id,
        usuarioId,
      );
      await _conferirCategoria(
        categoriaId,
        usuarioId,
        tipo,
        aceitaDesativada: categoriaId == lancamento.categoriaId,
      );
      await _lancamentos.atualizar(
        id,
        usuarioId,
        LancamentosCompanion(
          categoriaId: Value(categoriaId),
          valor: Value(valor),
          dataLancamento: Value(DateTime(data.year, data.month, data.day)),
          descricao: Value(texto.isEmpty ? null : texto),
        ),
      );
      final meses = <DateTime>{
        if (anterior.tipo == TipoLancamento.despesa)
          _mes(lancamento.dataLancamento),
        if (tipo == TipoLancamento.despesa) _mes(data),
      };
      return [
        for (final mes in meses) ...await _orcamento.verificarLimites(mes),
      ];
    });
  }

  Future<void> excluir(final int id) async {
    final usuarioId = _sessao.usuarioId;
    await _db.transaction(() async {
      final (:lancamento, :categoria) = await _existente(id, usuarioId);
      await _lancamentos.excluir(id, usuarioId);
      if (categoria.tipo == TipoLancamento.despesa) {
        await _orcamento.verificarLimites(lancamento.dataLancamento);
      }
    });
  }

  String _validar(final Decimal valor, final String? descricao) {
    switch (problemaDoValor(valor)) {
      case ProblemaDoValor.naoPositivo:
        throw const FalhaDoLancamento('Informe um valor maior que zero');
      case ProblemaDoValor.casasDemais:
        throw const FalhaDoLancamento('Use no máximo 2 casas decimais');
      case ProblemaDoValor.acimaDoMaximo:
        throw const FalhaDoLancamento('Valor acima do máximo permitido');
      case null:
    }
    final texto = descricao?.trim() ?? '';
    if (texto.length > tamanhoMaximoDaDescricao) {
      throw const FalhaDoLancamento('Descrição longa demais');
    }
    return texto;
  }

  Future<LancamentoComCategoria> _existente(
    final int id,
    final int usuarioId,
  ) async =>
      await _lancamentos.porId(id, usuarioId) ??
      (throw const FalhaDoLancamento('Lançamento não encontrado'));

  Future<void> _conferirCategoria(
    final int categoriaId,
    final int usuarioId,
    final TipoLancamento tipo, {
    final bool aceitaDesativada = false,
  }) async {
    final categoria = await _categorias.porId(categoriaId, usuarioId);
    if (categoria == null) {
      throw const FalhaDoLancamento('Categoria não encontrada');
    }
    if (!categoria.ativa && !aceitaDesativada) {
      throw const FalhaDoLancamento('Esta categoria está desativada');
    }
    if (categoria.tipo != tipo) {
      throw FalhaDoLancamento(
        'Escolha uma categoria de ${tipo.rotulo.toLowerCase()}',
      );
    }
  }

  static DateTime _mes(final DateTime data) => DateTime(data.year, data.month);
}
