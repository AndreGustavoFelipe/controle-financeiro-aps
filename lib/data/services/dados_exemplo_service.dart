import 'dart:math';

import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/local/dao/limite_dao.dart';
import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

typedef _Exemplo = ({
  String categoria,
  String descricao,
  String valor,
  bool doMesAtual,
});

const List<_Exemplo> _receitas = [
  (
    categoria: 'Salário',
    descricao: 'Salário',
    valor: '4500',
    doMesAtual: false,
  ),
  (categoria: 'Salário', descricao: 'Salário', valor: '4500', doMesAtual: true),
  (
    categoria: 'Renda extra',
    descricao: 'Trabalho freelance',
    valor: '800',
    doMesAtual: false,
  ),
];

const List<_Exemplo> _despesas = [
  (
    categoria: 'Moradia',
    descricao: 'Aluguel',
    valor: '1200',
    doMesAtual: false,
  ),
  (
    categoria: 'Alimentação',
    descricao: 'Supermercado',
    valor: '410.25',
    doMesAtual: false,
  ),
  (
    categoria: 'Contas e serviços',
    descricao: 'Energia elétrica',
    valor: '172.80',
    doMesAtual: false,
  ),
  (
    categoria: 'Contas e serviços',
    descricao: 'Internet',
    valor: '99.90',
    doMesAtual: false,
  ),
  (
    categoria: 'Transporte',
    descricao: 'Combustível',
    valor: '230',
    doMesAtual: false,
  ),
  (
    categoria: 'Saúde',
    descricao: 'Farmácia',
    valor: '54.90',
    doMesAtual: false,
  ),
  (
    categoria: 'Educação',
    descricao: 'Curso online',
    valor: '149',
    doMesAtual: false,
  ),
  (
    categoria: 'Compras',
    descricao: 'Roupas',
    valor: '189.90',
    doMesAtual: false,
  ),
  (categoria: 'Moradia', descricao: 'Aluguel', valor: '1200', doMesAtual: true),
  (
    categoria: 'Alimentação',
    descricao: 'Supermercado',
    valor: '320',
    doMesAtual: true,
  ),
  (
    categoria: 'Alimentação',
    descricao: 'Padaria',
    valor: '45.50',
    doMesAtual: true,
  ),
  (
    categoria: 'Alimentação',
    descricao: 'Restaurante',
    valor: '89.90',
    doMesAtual: true,
  ),
  (
    categoria: 'Transporte',
    descricao: 'Combustível',
    valor: '250',
    doMesAtual: true,
  ),
  (
    categoria: 'Transporte',
    descricao: 'Aplicativo de transporte',
    valor: '38.70',
    doMesAtual: true,
  ),
  (categoria: 'Lazer', descricao: 'Cinema', valor: '60', doMesAtual: true),
  (
    categoria: 'Contas e serviços',
    descricao: 'Energia elétrica',
    valor: '185.30',
    doMesAtual: true,
  ),
  (
    categoria: 'Contas e serviços',
    descricao: 'Internet',
    valor: '99.90',
    doMesAtual: true,
  ),
  (categoria: 'Saúde', descricao: 'Farmácia', valor: '72.40', doMesAtual: true),
];

// Com as despesas do mês atual acima: Alimentação fica em 91%, Transporte em
// 115% e Lazer em 20%.
const Map<String, String> _limitesDoMesAtual = {
  'Alimentação': '500',
  'Transporte': '250',
  'Lazer': '300',
};

class DadosExemploService {
  DadosExemploService({
    required final CategoriaDao categorias,
    required final LancamentoDao lancamentos,
    required final LimiteDao limites,
    required final OrcamentoService orcamento,
    final DateTime Function()? agora,
    final int semente = 2026,
  }) : _categorias = categorias,
       _lancamentos = lancamentos,
       _limites = limites,
       _orcamento = orcamento,
       _agora = agora ?? DateTime.now,
       _semente = semente;

  final CategoriaDao _categorias;
  final LancamentoDao _lancamentos;
  final LimiteDao _limites;
  final OrcamentoService _orcamento;
  final DateTime Function() _agora;
  final int _semente;

  /// Só banco: roda dentro da transação do cadastro.
  Future<void> gerarPara(final int usuarioId) async {
    final agora = _agora();
    final sorteio = Random(_semente);
    final mesAtual = DateTime(agora.year, agora.month);
    final mesAnterior = DateTime(agora.year, agora.month - 1);
    final diasDoMesAnterior = DateTime(agora.year, agora.month, 0).day;
    final categorias = {
      for (final categoria in await _categorias.listar(
        usuarioId,
        apenasAtivas: true,
      ))
        categoria.nome: categoria.id,
    };

    DateTime dataDe(final _Exemplo exemplo, final int dia) => exemplo.doMesAtual
        ? DateTime(mesAtual.year, mesAtual.month, dia)
        : DateTime(mesAnterior.year, mesAnterior.month, dia);

    Future<void> inserir(final _Exemplo exemplo, final DateTime data) =>
        _lancamentos.inserir(
          LancamentosCompanion.insert(
            usuarioId: usuarioId,
            categoriaId: categorias[exemplo.categoria]!,
            valor: Decimal.parse(exemplo.valor),
            dataLancamento: data,
            descricao: Value(exemplo.descricao),
          ),
        );

    for (final receita in _receitas) {
      await inserir(
        receita,
        dataDe(receita, receita.doMesAtual ? min(5, agora.day) : 5),
      );
    }
    for (final despesa in _despesas) {
      final ultimoDia = despesa.doMesAtual ? agora.day : diasDoMesAnterior;
      await inserir(despesa, dataDe(despesa, 1 + sorteio.nextInt(ultimoDia)));
    }
    for (final MapEntry(key: nome, value: limite)
        in _limitesDoMesAtual.entries) {
      await _limites.gravar(
        usuarioId: usuarioId,
        categoriaId: categorias[nome]!,
        competencia: mesAtual,
        limite: Decimal.parse(limite),
      );
    }
    await _orcamento.verificarLimites(mesAtual, usuarioId: usuarioId);
  }
}
