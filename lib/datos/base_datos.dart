// Contratos de la capa de datos. La app solo conoce estas interfaces; hay
// dos implementaciones:
//   - memoria (modo demo, sin internet)      -> datos/memoria/
//   - Firebase (Firestore + Authentication)  -> datos/firebase/
// Cambiar de una a otra es una sola línea en lib/config.dart.

class Documento {
  final String id;
  final Map<String, dynamic> datos;
  const Documento(this.id, this.datos);
}

abstract class BaseDatos {
  /// Escucha una colección completa o filtrada por `campo == igualA`.
  /// Emite la lista actual y vuelve a emitir con cada cambio.
  Stream<List<Documento>> escuchar(
    String coleccion, {
    String? campo,
    Object? igualA,
  });

  Stream<Map<String, dynamic>?> escucharDocumento(String coleccion, String id);

  Future<Map<String, dynamic>?> leer(String coleccion, String id);

  /// Crea o reemplaza el documento.
  Future<void> guardar(String coleccion, String id, Map<String, dynamic> datos);

  /// Modifica solo los campos indicados.
  Future<void> actualizar(
    String coleccion,
    String id,
    Map<String, dynamic> campos,
  );

  Future<void> eliminar(String coleccion, String id);

  /// Genera un id nuevo para un documento de la colección.
  String nuevoId(String coleccion);

  /// Contador atómico (para folios PED-00001, PED-00002...).
  Future<int> siguienteConsecutivo(String contador);
}

abstract class ServicioAutenticacion {
  String? get usuarioActualId;

  /// Regresa el id del usuario. Lanza ErrorNegocio si falla.
  Future<String> iniciarSesion(String correo, String contrasena);

  /// Crea la cuenta e inicia sesión con ella (registro de cliente).
  Future<String> registrar(String correo, String contrasena);

  /// Crea una cuenta SIN cambiar la sesión actual (lo usa el administrador
  /// para dar de alta Personal y Repartidores).
  Future<String> crearCuentaComoAdmin(String correo, String contrasena);

  /// Envía el correo para restablecer la contraseña.
  /// Regresa el mensaje que se muestra al usuario.
  Future<String> recuperarAcceso(String correo);

  Future<void> cambiarContrasena(String actual, String nueva);

  Future<void> cerrarSesion();
}

/// Nombres de las colecciones (iguales en memoria y en Firestore).
abstract final class Colecciones {
  static const usuarios = 'usuarios';
  static const categorias = 'categorias';
  static const productos = 'productos';
  static const pedidos = 'pedidos';
  static const carritos = 'carritos';
  static const direcciones = 'direcciones';
  static const asignaciones = 'asignaciones';
  static const observaciones = 'observaciones';
  static const evidencias = 'evidencias';
  static const notificaciones = 'notificaciones';
  static const contadores = 'contadores';
}
