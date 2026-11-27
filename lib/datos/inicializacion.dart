import 'package:firebase_core/firebase_core.dart';

import '../config.dart';
import '../estado/app_estado.dart';
import '../firebase_options.dart';
import 'datos_ejemplo.dart';
import 'firebase/autenticacion_firebase.dart';
import 'firebase/base_datos_firestore.dart';
import 'memoria/autenticacion_memoria.dart';
import 'memoria/base_datos_memoria.dart';
import 'avisos_telefono.dart';

/// Crea el estado de la app con la fuente de datos elegida en config.dart.
Future<AppEstado> crearEstado() async {
  AvisosTelefono avisos = AvisosLocales();
  try {
    await avisos.iniciar();
  } catch (_) {
    avisos = const AvisosSilenciosos(); // si falla, la app sigue sin avisos
  }
  if (usarFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return AppEstado(
      db: BaseDatosFirestore(),
      auth: AutenticacionFirebase(),
      modoDemo: false,
      avisos: avisos,
    );
  }
  final db = BaseDatosMemoria();
  final auth = AutenticacionMemoria();
  await cargarDatosDemo(db, auth);
  return AppEstado(db: db, auth: auth, modoDemo: true, avisos: avisos);
}
