// Ayudas para convertir los mapas de la base de datos a tipos de Dart.
// Las fechas se guardan como milisegundos desde 1970 (UTC), así funcionan
// igual en la base de datos en memoria y en Firestore.

DateTime? fechaDesde(Object? valor) =>
    valor is int ? DateTime.fromMillisecondsSinceEpoch(valor, isUtc: true) : null;

int? fechaAMapa(DateTime? fecha) => fecha?.toUtc().millisecondsSinceEpoch;

double numeroDesde(Object? valor) => valor is num ? valor.toDouble() : 0;

String textoDesde(Object? valor) => valor is String ? valor : '';
