import '../../logica/seguridad_contrasena.dart';
import '../../modelos/error_negocio.dart';
import '../base_datos.dart';

/// Autenticación del modo demo. Guarda solo el HASH de cada contraseña
/// (PBKDF2 con sal), nunca el texto.
class AutenticacionMemoria implements ServicioAutenticacion {
  final _cuentas = <String, ({String uid, String hash})>{};
  String? _actual;
  int _siguiente = 1;

  String _clave(String correo) => correo.trim().toLowerCase();

  /// Crea una cuenta con un id fijo (lo usan los datos de ejemplo).
  String crearCuenta(String correo, String contrasena, {String? uid}) {
    final clave = _clave(correo);
    if (_cuentas.containsKey(clave)) {
      throw const ErrorNegocio('Ya existe una cuenta con ese correo.');
    }
    final id = uid ?? 'u-${_siguiente++}';
    _cuentas[clave] = (uid: id, hash: crearHashContrasena(contrasena));
    return id;
  }

  @override
  String? get usuarioActualId => _actual;

  @override
  Future<String> iniciarSesion(String correo, String contrasena) async {
    final c = _cuentas[_clave(correo)];
    if (c == null || !verificarContrasena(contrasena, c.hash)) {
      throw const ErrorNegocio('Correo o contraseña incorrectos.');
    }
    return _actual = c.uid;
  }

  @override
  Future<String> registrar(String correo, String contrasena) async =>
      _actual = crearCuenta(correo, contrasena);

  @override
  Future<String> crearCuentaComoAdmin(String correo, String contrasena) async =>
      crearCuenta(correo, contrasena);

  @override
  Future<String> recuperarAcceso(String correo) async =>
      _cuentas.containsKey(_clave(correo))
      ? 'Modo demo: no se envían correos. Pide al administrador que '
            'restablezca tu acceso.'
      : 'No hay una cuenta con ese correo.';

  @override
  Future<void> cambiarContrasena(String actual, String nueva) async {
    final entrada = _cuentas.entries.where((e) => e.value.uid == _actual);
    if (entrada.isEmpty) throw const ErrorNegocio('No hay sesión activa.');
    final e = entrada.first;
    if (!verificarContrasena(actual, e.value.hash)) {
      throw const ErrorNegocio('La contraseña actual no es correcta.');
    }
    _cuentas[e.key] = (uid: e.value.uid, hash: crearHashContrasena(nueva));
  }

  @override
  Future<void> cerrarSesion() async => _actual = null;
}
