import 'package:decimal/decimal.dart';

final Decimal valorMaximo = Decimal.parse('9999999999.99');

enum ProblemaDoValor { naoPositivo, casasDemais, acimaDoMaximo }

ProblemaDoValor? problemaDoValor(final Decimal valor) {
  if (valor <= Decimal.zero) return ProblemaDoValor.naoPositivo;
  if (valor.scale > 2) return ProblemaDoValor.casasDemais;
  if (valor > valorMaximo) return ProblemaDoValor.acimaDoMaximo;
  return null;
}
