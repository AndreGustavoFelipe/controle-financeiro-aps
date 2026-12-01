import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';

typedef CategoriaPadrao = ({String nome, TipoLancamento tipo});

const List<CategoriaPadrao> categoriasPadrao = [
  (nome: 'Salário', tipo: TipoLancamento.receita),
  (nome: 'Renda extra', tipo: TipoLancamento.receita),
  (nome: 'Rendimentos', tipo: TipoLancamento.receita),
  (nome: 'Outras receitas', tipo: TipoLancamento.receita),
  (nome: 'Alimentação', tipo: TipoLancamento.despesa),
  (nome: 'Moradia', tipo: TipoLancamento.despesa),
  (nome: 'Transporte', tipo: TipoLancamento.despesa),
  (nome: 'Saúde', tipo: TipoLancamento.despesa),
  (nome: 'Educação', tipo: TipoLancamento.despesa),
  (nome: 'Lazer', tipo: TipoLancamento.despesa),
  (nome: 'Contas e serviços', tipo: TipoLancamento.despesa),
  (nome: 'Compras', tipo: TipoLancamento.despesa),
  (nome: 'Outras despesas', tipo: TipoLancamento.despesa),
];
