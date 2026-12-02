enum Periodicidade {
  mensal(1, 'Mensal'),
  semestral(6, 'Semestral'),
  anual(12, 'Anual');

  const Periodicidade(this.meses, this.rotulo);

  final int meses;
  final String rotulo;
}
