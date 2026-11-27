import 'conversion.dart';

/// Dirección guardada de un cliente. [activa] = false es la baja lógica:
/// los pedidos ya guardan una copia del texto, así el historial no cambia.
class Direccion {
  final String id;
  final String usuarioId;
  final String alias;
  final String calle;
  final String numero;
  final String colonia;
  final String ciudad;
  final String codigoPostal;
  final double? latitud;
  final double? longitud;
  final bool principal;
  final bool activa;

  const Direccion({
    required this.id,
    required this.usuarioId,
    required this.alias,
    required this.calle,
    required this.numero,
    required this.colonia,
    required this.ciudad,
    required this.codigoPostal,
    this.latitud,
    this.longitud,
    this.principal = false,
    this.activa = true,
  });

  bool get tieneUbicacion => latitud != null && longitud != null;

  String get textoCompleto =>
      '$calle $numero, $colonia, $ciudad, C.P. $codigoPostal';

  Direccion copyWith({bool? principal, bool? activa}) => Direccion(
    id: id,
    usuarioId: usuarioId,
    alias: alias,
    calle: calle,
    numero: numero,
    colonia: colonia,
    ciudad: ciudad,
    codigoPostal: codigoPostal,
    latitud: latitud,
    longitud: longitud,
    principal: principal ?? this.principal,
    activa: activa ?? this.activa,
  );

  Map<String, dynamic> toMap() => {
    'usuarioId': usuarioId,
    'alias': alias,
    'calle': calle,
    'numero': numero,
    'colonia': colonia,
    'ciudad': ciudad,
    'codigoPostal': codigoPostal,
    'latitud': latitud,
    'longitud': longitud,
    'principal': principal,
    'activa': activa,
  };

  factory Direccion.fromMap(String id, Map<String, dynamic> m) => Direccion(
    id: id,
    usuarioId: textoDesde(m['usuarioId']),
    alias: textoDesde(m['alias']),
    calle: textoDesde(m['calle']),
    numero: textoDesde(m['numero']),
    colonia: textoDesde(m['colonia']),
    ciudad: textoDesde(m['ciudad']),
    codigoPostal: textoDesde(m['codigoPostal']),
    latitud: (m['latitud'] as num?)?.toDouble(),
    longitud: (m['longitud'] as num?)?.toDouble(),
    principal: m['principal'] == true,
    activa: m['activa'] != false,
  );
}
