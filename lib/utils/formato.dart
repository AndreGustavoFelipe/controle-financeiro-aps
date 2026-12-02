import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

const _localidade = 'pt_BR';

final _numeroBrasileiro = RegExp(r'^(\d{1,3}(?:\.\d{3})+|\d+)(?:,(\d*))?$');

String formatarMoeda(final Decimal valor) {
  final arredondado = valor.round(scale: 2);
  final sinal = arredondado < Decimal.zero ? '-' : '';
  return '${sinal}R\$ ${formatarValor(arredondado.abs())}';
}

/// Sem o símbolo da moeda: o formato que o `lerDecimal` lê de volta.
String formatarValor(final Decimal valor) {
  final arredondado = valor.round(scale: 2);
  final fixo = arredondado.abs().toStringAsFixed(2);
  final ponto = fixo.indexOf('.');
  final inteiro = _agruparMilhares(fixo.substring(0, ponto));
  final centavos = fixo.substring(ponto + 1);
  final sinal = arredondado < Decimal.zero ? '-' : '';
  return '$sinal$inteiro,$centavos';
}

String formatarPercentual(final Decimal percentual) =>
    '${percentual.toStringAsFixed(1).replaceAll('.', ',')}%';

String formatarData(final DateTime data) =>
    DateFormat('dd/MM/yyyy', _localidade).format(data);

String formatarMes(final DateTime mes) =>
    DateFormat.yMMMM(_localidade).format(mes);

String formatarMesCurto(final DateTime mes) =>
    DateFormat.MMM(_localidade).format(mes).replaceAll('.', '');

/// Aceita "1.234,56", "1234,56", "10" e "10,5"; o ponto só vale como milhar.
/// Lê todas as casas: quem recusa mais de 2 é a validação, com a frase certa.
Decimal? lerDecimal(final String texto) {
  final achado = _numeroBrasileiro.firstMatch(texto.trim());
  if (achado == null) return null;
  final inteiro = achado.group(1)!.replaceAll('.', '');
  final fracao = achado.group(2) ?? '';
  return Decimal.parse(fracao.isEmpty ? inteiro : '$inteiro.$fracao');
}

String _agruparMilhares(final String digitos) {
  final grupos = <String>[];
  for (var fim = digitos.length; fim > 0; fim -= 3) {
    grupos.insert(0, digitos.substring(fim > 3 ? fim - 3 : 0, fim));
  }
  return grupos.join('.');
}
