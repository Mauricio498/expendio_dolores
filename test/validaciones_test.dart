import 'package:expendio_dolores/logica/validaciones.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('requerido', () {
    expect(validarRequerido('  '), isNotNull);
    expect(validarRequerido('a'), isNull);
  });

  test('correo', () {
    expect(validarCorreo('ana@utng.edu.mx'), isNull);
    expect(validarCorreo('ana@utng'), isNotNull);
    expect(validarCorreo(''), isNotNull);
  });

  test('teléfono de 10 dígitos', () {
    expect(validarTelefono('418 123 4567'), isNull);
    expect(validarTelefono('418-123-4567'), isNull);
    expect(validarTelefono('12345'), isNotNull);
  });

  test('contraseña segura', () {
    expect(validarContrasena('abc12345'), isNull);
    expect(validarContrasena('abc123'), isNotNull);
    expect(validarContrasena('12345678'), isNotNull);
    expect(validarContrasena('abcdefgh'), isNotNull);
  });

  test('precio y código postal', () {
    expect(validarPrecio('36.5'), isNull);
    expect(validarPrecio('0'), isNotNull);
    expect(validarPrecio('abc'), isNotNull);
    expect(validarCodigoPostal('37800'), isNull);
    expect(validarCodigoPostal('378'), isNotNull);
  });

  test('evidencia: formato y tamaño', () {
    expect(validarArchivoEvidencia('foto.JPG', 200 * 1024), isNull);
    expect(validarArchivoEvidencia('foto.gif', 1000), isNotNull);
    expect(validarArchivoEvidencia('foto.png', 0), isNotNull);
    expect(
      validarArchivoEvidencia('foto.png', tamanoMaximoEvidencia + 1),
      isNotNull,
    );
    expect(extensionDe('a.b.jpeg'), 'jpeg');
    expect(extensionDe('sinextension'), '');
  });
}
