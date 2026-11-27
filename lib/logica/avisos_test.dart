import 'package:expendio_dolores/logica/avisos.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/notificacion.dart';
import 'package:flutter_test/flutter_test.dart';

Notificacion _n(String id, {bool leida = false}) => Notificacion(
  id: id,
  usuarioId: 'u1',
  tipo: TipoNotificacion.pedido,
  mensaje: 'Mensaje $id',
  fecha: DateTime.utc(2026, 11, 27),
  leida: leida,
);

void main() {
  test('solo avisa las nuevas y no leídas', () {
    final r = notificacionesPorAvisar(
      [_n('a'), _n('b'), _n('c', leida: true)],
      {'a'},
    );
    expect(r.map((n) => n.id), ['b']);
  });

  test('sin nada nuevo no avisa', () {
    expect(notificacionesPorAvisar([_n('a')], {'a'}), isEmpty);
  });

  test('el id del aviso es estable y no negativo', () {
    expect(idAviso('notificaciones-15'), idAviso('notificaciones-15'));
    expect(idAviso('notificaciones-15') >= 0, isTrue);
  });
}