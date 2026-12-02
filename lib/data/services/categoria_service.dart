import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/services/falha_da_categoria.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/nome_da_categoria.dart';

class CategoriaService {
  CategoriaService({
    required final CategoriaDao dao,
    required final SessaoService sessao,
  }) : _dao = dao,
       _sessao = sessao;

  final CategoriaDao _dao;
  final SessaoService _sessao;

  Future<List<Categoria>> listar({
    final TipoLancamento? tipo,
    final bool apenasAtivas = false,
  }) => _dao.listar(_sessao.usuarioId, tipo: tipo, apenasAtivas: apenasAtivas);

  Future<int> criar({
    required final String nome,
    required final TipoLancamento tipo,
  }) async {
    final texto = nome.trim();
    if (texto.isEmpty) throw const FalhaDaCategoria('Informe o nome');
    if (texto.length > tamanhoMaximoDoNomeDaCategoria) {
      throw const FalhaDaCategoria('Nome longo demais');
    }
    final usuarioId = _sessao.usuarioId;
    final chave = chaveDoNomeDaCategoria(texto);
    final doTipo = await _dao.listar(usuarioId, tipo: tipo);
    if (doTipo.any((final c) => chaveDoNomeDaCategoria(c.nome) == chave)) {
      throw const FalhaDaCategoria('Já existe uma categoria com esse nome');
    }
    return _dao.inserir(
      CategoriasCompanion.insert(usuarioId: usuarioId, nome: texto, tipo: tipo),
    );
  }

  Future<void> desativar(final int id) async {
    final alteradas = await _dao.desativar(id, _sessao.usuarioId);
    if (alteradas == 0) {
      throw const FalhaDaCategoria('Categoria não encontrada');
    }
  }
}
