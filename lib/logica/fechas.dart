// Zona horaria de la aplicación. Todas las fechas se guardan en UTC y se
// muestran en la hora de Dolores Hidalgo, Gto.
// México dejó el horario de verano en 2022, así que el centro del país está
// fijo en UTC-6 todo el año.

const String zonaHoraria = 'America/Mexico_City';
const Duration desfaseZona = Duration(hours: -6);

/// Convierte una fecha a la hora local de la app (independiente de la
/// zona del teléfono).
DateTime aHoraLocal(DateTime fecha) => fecha.toUtc().add(desfaseZona);

/// Fecha "ahora" en UTC, lista para guardar.
DateTime ahoraUtc() => DateTime.now().toUtc();

String _dos(int n) => n.toString().padLeft(2, '0');

const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// 24 nov 2026
String formatoFecha(DateTime fecha) {
  final l = aHoraLocal(fecha);
  return '${l.day} ${_meses[l.month - 1]} ${l.year}';
}

/// 14:05
String formatoHora(DateTime fecha) {
  final l = aHoraLocal(fecha);
  return '${_dos(l.hour)}:${_dos(l.minute)}';
}

/// 24 nov 2026 · 14:05
String formatoFechaHora(DateTime fecha) =>
    '${formatoFecha(fecha)} · ${formatoHora(fecha)}';

/// ¿Ambas fechas caen en el mismo día en la hora local de la app?
bool mismoDiaLocal(DateTime a, DateTime b) {
  final x = aHoraLocal(a), y = aHoraLocal(b);
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

/// Convierte una fecha y hora escritas en la hora local de la app a UTC.
DateTime utcDesdeHoraLocal(int anio, int mes, int dia, int hora, int minuto) =>
    DateTime.utc(anio, mes, dia, hora, minuto).subtract(desfaseZona);
