enum FaixaAlerta {
  oitenta(80, '80% do limite'),
  cem(100, 'Limite atingido');

  const FaixaAlerta(this.percentual, this.rotulo);

  final int percentual;
  final String rotulo;
}
