import 'package:expendio_dolores/logica/seguridad_contrasena.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PBKDF2-SHA256 coincide con el vector de prueba estándar', () {
    // Vectores de RFC 7914: password / salt
    expect(
      crearHashContrasena('password', sal: 'c2FsdA==', iteraciones: 1),
      'pbkdf2\$1\$c2FsdA==\$Eg+2z/z4syxD5yJSVsT4N6hlSMkszDVICAWYfLcL4Xs=',
    );
    expect(
      crearHashContrasena('password', sal: 'c2FsdA==', iteraciones: 4096),
      'pbkdf2\$4096\$c2FsdA==\$xeR41ZKIyEGqUw22hFxMjZYok6ABzk4RpJY4c6qYE0o=',
    );
  });

  test('el hash no contiene la contraseña y verifica bien', () {
    final hash = crearHashContrasena('Pan12345');
    expect(hash.contains('Pan12345'), isFalse);
    expect(verificarContrasena('Pan12345', hash), isTrue);
    expect(verificarContrasena('pan12345', hash), isFalse);
  });

  test('misma contraseña, distinta sal, distinto hash', () {
    expect(crearHashContrasena('abc12345'), isNot(crearHashContrasena('abc12345')));
  });

  test('un hash con formato inválido no verifica', () {
    expect(verificarContrasena('x', 'texto-plano'), isFalse);
  });
}
