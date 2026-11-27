import 'conversion.dart';
import 'enums.dart';

/// Cuenta de la aplicación. La contraseña NO forma parte del modelo:
/// la guarda el servicio de autenticación como hash seguro.
class Usuario {
  final String id;
  final String nombre;
  final String telefono;
  final String correo;
  final Rol rol;
  final EstadoCuenta estado;
  final DateTime fechaRegistro;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.correo,
    required this.rol,
    required this.estado,
    required this.fechaRegistro,
  });

  bool get activo => estado == EstadoCuenta.activo;

  Usuario copyWith({
    String? nombre,
    String? telefono,
    String? correo,
    Rol? rol,
    EstadoCuenta? estado,
  }) => Usuario(
    id: id,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    correo: correo ?? this.correo,
    rol: rol ?? this.rol,
    estado: estado ?? this.estado,
    fechaRegistro: fechaRegistro,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'telefono': telefono,
    'correo': correo,
    'rol': rol.name,
    'estado': estado.name,
    'fechaRegistro': fechaAMapa(fechaRegistro),
  };

  factory Usuario.fromMap(String id, Map<String, dynamic> m) => Usuario(
    id: id,
    nombre: textoDesde(m['nombre']),
    telefono: textoDesde(m['telefono']),
    correo: textoDesde(m['correo']),
    rol: enumDesde(Rol.values, m['rol'], Rol.cliente),
    estado: enumDesde(EstadoCuenta.values, m['estado'], EstadoCuenta.inactivo),
    fechaRegistro: fechaDesde(m['fechaRegistro']) ?? DateTime.now().toUtc(),
  );
}
