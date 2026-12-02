import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';

final Decimal valorMaximo = Decimal.parse('9999999999.99');

enum ProblemaDoValor { naoPositivo, casasDemais, acimaDoMaximo }

ProblemaDoValor? problemaDoValor(final Decimal valor) {
  if (valor <= Decimal.zero) return ProblemaDoValor.naoPositivo;
  if (valor.scale > 2) return ProblemaDoValor.casasDemais;
  if (valor > valorMaximo) return ProblemaDoValor.acimaDoMaximo;
  return null;
}

/// O texto que não vira número também chega nulo; [vazio] separa o campo
/// apagado do valor digitado errado.
Pendencia? pendenciaDoValor(
  final Enum campo,
  final Decimal? valor, {
  required final bool vazio,
}) {
  if (valor == null) {
    return vazio
        ? Pendencia(
            campo: campo,
            mensagem: 'Informe o valor',
            antesDaTentativa: AntesDaTentativa.oculta,
          )
        : Pendencia(
            campo: campo,
            mensagem: 'Valor inválido',
            explicacao: 'Use só números e vírgula, como 1.234,56.',
            solucoes: const ['Confira os dígitos e a vírgula'],
          );
  }
  return switch (problemaDoValor(valor)) {
    ProblemaDoValor.naoPositivo => Pendencia(
      campo: campo,
      mensagem: 'Informe um valor maior que zero',
      antesDaTentativa: AntesDaTentativa.oculta,
    ),
    ProblemaDoValor.casasDemais => Pendencia(
      campo: campo,
      mensagem: 'Use no máximo 2 casas decimais',
      solucoes: const ['Arredonde para os centavos'],
    ),
    ProblemaDoValor.acimaDoMaximo => Pendencia(
      campo: campo,
      mensagem: 'Valor acima do máximo',
      explicacao: 'O maior valor aceito é ${formatarMoeda(valorMaximo)}.',
      solucoes: const ['Confira os dígitos do valor'],
    ),
    null => null,
  };
}
