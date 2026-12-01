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

  Future<List<LancamentoComCategoria>> historico() =>
      _lancamentos.listar(_sessao.usuarioId);

  Future<LancamentoRegistrado> registrar({
    required final TipoLancamento tipo,
    required final int categoriaId,
    required final Decimal valor,
    required final DateTime data,
    final String? descricao,
  }) async {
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
    final usuarioId = _sessao.usuarioId;
    return _db.transaction(() async {
      final categoria = await _categorias.porId(categoriaId, usuarioId);
      if (categoria == null) {
        throw const FalhaDoLancamento('Categoria não encontrada');
      }
      if (!categoria.ativa) {
        throw const FalhaDoLancamento('Esta categoria está desativada');
      }
      if (categoria.tipo != tipo) {
        throw FalhaDoLancamento(
          'Escolha uma categoria de ${tipo.rotulo.toLowerCase()}',
        );
      }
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
}
