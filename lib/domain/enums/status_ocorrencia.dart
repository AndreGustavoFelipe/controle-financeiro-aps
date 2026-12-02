enum StatusOcorrencia {
  pendente('Pendente'),
  confirmada('Confirmada'),
  ignorada('Ignorada');

  const StatusOcorrencia(this.rotulo);

  final String rotulo;
}
