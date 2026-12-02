enum TipoLancamento {
  receita('Receita', 'Receitas'),
  despesa('Despesa', 'Despesas');

  const TipoLancamento(this.rotulo, this.rotuloPlural);

  final String rotulo;
  final String rotuloPlural;
}
