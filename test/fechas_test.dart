import 'package:expendio_dolores/logica/fechas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la hora local es UTC-6', () {
    final utc = DateTime.utc(2026, 11, 24, 20, 5);
    expect(formatoHora(utc), '14:05');
    expect(formatoFecha(utc), '24 nov 2026');
    expect(formatoFechaHora(utc), '24 nov 2026 · 14:05');
  });

  test('el día local cambia a las 06:00 UTC', () {
    // 25 nov 03:00 UTC = 24 nov 21:00 en Dolores Hidalgo
    expect(
      mismoDiaLocal(DateTime.utc(2026, 11, 25, 3), DateTime.utc(2026, 11, 24, 18)),
      isTrue,
    );
    expect(
      mismoDiaLocal(DateTime.utc(2026, 11, 25, 7), DateTime.utc(2026, 11, 24, 18)),
      isFalse,
    );
  });

  test('hora local de la app a UTC', () {
    expect(utcDesdeHoraLocal(2026, 11, 24, 14, 5), DateTime.utc(2026, 11, 24, 20, 5));
    expect(utcDesdeHoraLocal(2026, 11, 24, 21, 0), DateTime.utc(2026, 11, 25, 3, 0));
  });
}
