import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:drift/drift.dart';

import 'conta.dart';

OrcamentoService criarOrcamento(
  final AppDatabase db,
  final SessaoService sessao,
) => OrcamentoService(
  limites: db.limiteDao,
  alertas: db.alertaDao,
  lancamentos: db.lancamentoDao,
  categorias: db.categoriaDao,
  db: db,
  sessao: sessao,
  agora: () => agoraFixo,
);

LancamentoService criarLancamentos(
  final AppDatabase db,
  final SessaoService sessao, {
  final OrcamentoService? orcamento,
}) => LancamentoService(
  lancamentos: db.lancamentoDao,
  categorias: db.categoriaDao,
  db: db,
  sessao: sessao,
  orcamento: orcamento ?? criarOrcamento(db, sessao),
);

Future<int> cadastrarUsuario(final Conta conta, final String email) async {
  await conta.conta.cadastrar(
    nome: 'Pessoa',
    email: email,
    senha: 'segredo',
    aceitouTermo: true,
  );
  return conta.sessao.usuarioId;
}

Future<Categoria> categoria(
  final AppDatabase db,
  final int usuarioId,
  final String nome,
  final TipoLancamento tipo,
) =>
    (db.select(db.categorias)..where(
          (final t) =>
              t.usuarioId.equals(usuarioId) &
              t.nome.equals(nome) &
              t.tipo.equalsValue(tipo),
        ))
        .getSingle();

Future<void> desativar(final AppDatabase db, final int categoriaId) =>
    (db.update(db.categorias)..where((final t) => t.id.equals(categoriaId)))
        .write(const CategoriasCompanion(ativa: Value(false)));

AnaliseService criarAnalise(
  final AppDatabase db,
  final SessaoService sessao, {
  final DateTime Function()? agora,
}) => AnaliseService(
  lancamentos: db.lancamentoDao,
  categorias: db.categoriaDao,
  alertas: db.alertaDao,
  sessao: sessao,
  agora: agora ?? () => agoraFixo,
);

RecorrenciaService criarRecorrencias(
  final AppDatabase db,
  final SessaoService sessao, {
  final OrcamentoService? orcamento,
  final DateTime Function()? agora,
}) => RecorrenciaService(
  recorrencias: db.recorrenciaDao,
  ocorrencias: db.ocorrenciaDao,
  lancamentos: db.lancamentoDao,
  categorias: db.categoriaDao,
  orcamento: orcamento ?? criarOrcamento(db, sessao),
  db: db,
  sessao: sessao,
  agora: agora ?? () => agoraFixo,
);
