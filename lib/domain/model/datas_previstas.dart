import 'package:controle_financeiro/domain/enums/periodicidade.dart';

/// Cada data é contada do dia original, não da anterior: 31/01 → 28/02 → 31/03.
List<DateTime> datasPrevistas(
  final DateTime inicio,
  final Periodicidade periodicidade,
  final DateTime ate,
) {
  final limite = DateTime(ate.year, ate.month, ate.day);
  final datas = <DateTime>[];
  for (var n = 0; ; n++) {
    final mes = DateTime(inicio.year, inicio.month + n * periodicidade.meses);
    final ultimoDia = DateTime(mes.year, mes.month + 1, 0).day;
    final data = DateTime(
      mes.year,
      mes.month,
      inicio.day < ultimoDia ? inicio.day : ultimoDia,
    );
    if (data.isAfter(limite)) return datas;
    datas.add(data);
  }
}
