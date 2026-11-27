import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../modelos/error_negocio.dart';
import '../base_datos.dart';

/// Firebase Authentication guarda las contraseñas con hash (scrypt);
/// la app nunca las escribe en Firestore.
class AutenticacionFirebase implements ServicioAutenticacion {
  final FirebaseAuth _auth;
  AutenticacionFirebase([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  @override
  String? get usuarioActualId => _auth.currentUser?.uid;

  @override
  Future<String> iniciarSesion(String correo, String contrasena) =>
      _intentar(() async {
        final c = await _auth.signInWithEmailAndPassword(
          email: correo.trim(),
          password: contrasena,
        );
        return c.user!.uid;
      });

  @override
  Future<String> registrar(String correo, String contrasena) =>
      _intentar(() async {
        final c = await _auth.createUserWithEmailAndPassword(
          email: correo.trim(),
          password: contrasena,
        );
        return c.user!.uid;
      });

  /// Con el SDK de cliente, crear una cuenta inicia sesión con ella. Para no
  /// sacar al administrador se usa una segunda instancia de Firebase.
  @override
  Future<String> crearCuentaComoAdmin(String correo, String contrasena) =>
      _intentar(() async {
        FirebaseApp secundaria;
        try {
          secundaria = Firebase.app('secundaria');
        } on FirebaseException {
          secundaria = await Firebase.initializeApp(
            name: 'secundaria',
            options: Firebase.app().options,
          );
        }
        final auth2 = FirebaseAuth.instanceFor(app: secundaria);
        final c = await auth2.createUserWithEmailAndPassword(
          email: correo.trim(),
          password: contrasena,
        );
        await auth2.signOut();
        return c.user!.uid;
      });

  @override
  Future<String> recuperarAcceso(String correo) => _intentar(() async {
    await _auth.sendPasswordResetEmail(email: correo.trim());
    return 'Si el correo está registrado, recibirás un enlace para '
        'restablecer tu contraseña. Revisa también la carpeta de spam.';
  });

  @override
  Future<void> cambiarContrasena(String actual, String nueva) =>
      _intentar(() async {
        final u = _auth.currentUser;
        if (u == null || u.email == null) {
          throw const ErrorNegocio('No hay sesión activa.');
        }
        await u.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: u.email!, password: actual),
        );
        await u.updatePassword(nueva);
      });

  @override
  Future<void> cerrarSesion() => _auth.signOut();

  Future<T> _intentar<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on FirebaseAuthException catch (e) {
      throw ErrorNegocio(_mensaje(e.code));
    }
  }

  String _mensaje(String codigo) => switch (codigo) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Correo o contraseña incorrectos.',
    'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
    'invalid-email' => 'El correo no es válido.',
    'weak-password' => 'La contraseña es demasiado débil.',
    'user-disabled' => 'La cuenta está deshabilitada.',
    'too-many-requests' => 'Demasiados intentos. Espera unos minutos.',
    'network-request-failed' => 'Sin conexión a internet.',
    'requires-recent-login' => 'Vuelve a iniciar sesión e inténtalo de nuevo.',
    _ => 'No se pudo completar la operación ($codigo).',
  };
}
