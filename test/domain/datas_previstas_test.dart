import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/model/datas_previstas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mensal: uma por mês, do início até a data inclusive', () {
    expect(
      datasPrevistas(
        DateTime(2026, 9, 10),
        Periodicidade.mensal,
        DateTime(2026, 12, 10),
      ),
      [
        DateTime(2026, 9, 10),
        DateTime(2026, 10, 10),
        DateTime(2026, 11, 10),
        DateTime(2026, 12, 10),
      ],
    );
  });

  test('semestral e anual atravessam o ano', () {
    expect(
      datasPrevistas(
        DateTime(2025, 3, 5),
        Periodicidade.semestral,
        DateTime(2026, 12, 1),
      ),
      [
        DateTime(2025, 3, 5),
        DateTime(2025, 9, 5),
        DateTime(2026, 3, 5),
        DateTime(2026, 9, 5),
      ],
    );
    expect(
      datasPrevistas(
        DateTime(2024, 12, 1),
        Periodicidade.anual,
        DateTime(2026, 12, 1),
      ),
      [DateTime(2024, 12, 1), DateTime(2025, 12, 1), DateTime(2026, 12, 1)],
    );
  });

  test('dia 31 cai no último dia do mês e volta ao 31 depois', () {
    expect(
      datasPrevistas(
        DateTime(2026, 1, 31),
        Periodicidade.mensal,
        DateTime(2026, 4, 30),
      ),
      [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
        DateTime(2026, 4, 30),
      ],
    );
    expect(
      datasPrevistas(
        DateTime(2024, 2, 29),
        Periodicidade.anual,
        DateTime(2025, 3, 1),
      ),
      [DateTime(2024, 2, 29), DateTime(2025, 2, 28)],
    );
  });

  test('início no futuro não gera nenhuma', () {
    expect(
      datasPrevistas(
        DateTime(2026, 12, 2),
        Periodicidade.mensal,
        DateTime(2026, 12, 1),
      ),
      isEmpty,
    );
  });

  test('até igual ao início gera uma, mesmo com hora no até', () {
    expect(
      datasPrevistas(
        DateTime(2026, 12, 1),
        Periodicidade.mensal,
        DateTime(2026, 12, 1, 14, 30),
      ),
      [DateTime(2026, 12, 1)],
    );
  });
}
