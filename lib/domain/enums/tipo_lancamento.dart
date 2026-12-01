enum TipoLancamento {
  receita('Receita'),
  despesa('Despesa');

  const TipoLancamento(this.rotulo);

  final String rotulo;
}
