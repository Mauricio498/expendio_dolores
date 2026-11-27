import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

// Hash de contraseñas para el MODO DEMO (datos en memoria).
// Con Firebase no se usa: Firebase Authentication guarda la contraseña con
// su propio hash (scrypt) y la app nunca la ve ni la guarda en Firestore.
//
// Algoritmo: PBKDF2-HMAC-SHA256 con sal aleatoria.
// Formato guardado: pbkdf2$<iteraciones>$<sal base64>$<hash base64>

const int iteracionesPorDefecto = 10000;

String generarSal([Random? aleatorio]) {
  final r = aleatorio ?? Random.secure();
  return base64Encode(List<int>.generate(16, (_) => r.nextInt(256)));
}

Uint8List _pbkdf2(List<int> contrasena, List<int> sal, int iteraciones) {
  final hmac = Hmac(sha256, contrasena);
  // Un solo bloque de 32 bytes: sal || INT(1)
  var u = hmac.convert([...sal, 0, 0, 0, 1]).bytes;
  final resultado = Uint8List.fromList(u);
  for (var i = 1; i < iteraciones; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < resultado.length; j++) {
      resultado[j] ^= u[j];
    }
  }
  return resultado;
}

String crearHashContrasena(
  String contrasena, {
  String? sal,
  int iteraciones = iteracionesPorDefecto,
}) {
  final s = sal ?? generarSal();
  final hash = _pbkdf2(utf8.encode(contrasena), base64Decode(s), iteraciones);
  return 'pbkdf2\$$iteraciones\$$s\$${base64Encode(hash)}';
}

bool verificarContrasena(String contrasena, String hashGuardado) {
  final partes = hashGuardado.split('\$');
  if (partes.length != 4 || partes[0] != 'pbkdf2') return false;
  final iteraciones = int.tryParse(partes[1]);
  if (iteraciones == null) return false;
  final esperado = crearHashContrasena(
    contrasena,
    sal: partes[2],
    iteraciones: iteraciones,
  );
  // Comparación en tiempo constante.
  if (esperado.length != hashGuardado.length) return false;
  var diferencia = 0;
  for (var i = 0; i < esperado.length; i++) {
    diferencia |= esperado.codeUnitAt(i) ^ hashGuardado.codeUnitAt(i);
  }
  return diferencia == 0;
}
