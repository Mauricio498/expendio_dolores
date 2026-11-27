import 'package:expendio_dolores/logica/estados_pedido.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:flutter_test/flutter_test.dart';

Pedido _pedido(EstadoPedido estado, TipoEntrega tipo) => Pedido(
  id: 'x',
  folio: 'PED-00001',
  clienteId: 'c1',
  clienteNombre: 'Cliente',
  clienteTelefono: '4181234567',
  fecha: DateTime.utc(2026, 11, 24, 18),
  tipoEntrega: tipo,
  detalles: const [],
  costoEnvio: 0,
  estado: estado,
  historial: const [],
);

void main() {
  const dom = TipoEntrega.domicilio;
  const rec = TipoEntrega.recogidaEstablecimiento;

  group('Transiciones del pedido', () {
    test('flujo normal a domicilio', () {
      expect(
        transicionPedidoValida(EstadoPedido.pendiente, EstadoPedido.confirmado, dom),
        isTrue,
      );
      expect(
        transicionPedidoValida(EstadoPedido.listo, EstadoPedido.enCamino, dom),
        isTrue,
      );
      expect(
        transicionPedidoValida(EstadoPedido.enCamino, EstadoPedido.entregaIncompleta, dom),
        isTrue,
      );
    });

    test('a domicilio no se entrega desde LISTO sin repartidor', () {
      expect(
        transicionPedidoValida(EstadoPedido.listo, EstadoPedido.entregado, dom),
        isFalse,
      );
    });

    test('recogida se entrega desde LISTO y nunca va EN_CAMINO', () {
      expect(
        transicionPedidoValida(EstadoPedido.listo, EstadoPedido.entregado, rec),
        isTrue,
      );
      expect(
        transicionPedidoValida(EstadoPedido.listo, EstadoPedido.enCamino, rec),
        isFalse,
      );
    });

    test('no se salta estados ni se reabre un pedido final', () {
      expect(
        transicionPedidoValida(EstadoPedido.pendiente, EstadoPedido.listo, dom),
        isFalse,
      );
      expect(
        transicionPedidoValida(EstadoPedido.entregado, EstadoPedido.pendiente, dom),
        isFalse,
      );
      expect(
        transicionPedidoValida(EstadoPedido.cancelado, EstadoPedido.confirmado, dom),
        isFalse,
      );
    });
  });

  group('Cancelación', () {
    test('el cliente solo cancela PENDIENTE', () {
      expect(puedeCancelar(_pedido(EstadoPedido.pendiente, dom), Rol.cliente), isTrue);
      expect(puedeCancelar(_pedido(EstadoPedido.confirmado, dom), Rol.cliente), isFalse);
    });

    test('el personal cancela PENDIENTE o CONFIRMADO', () {
      expect(puedeCancelar(_pedido(EstadoPedido.confirmado, dom), Rol.personal), isTrue);
      expect(puedeCancelar(_pedido(EstadoPedido.enPreparacion, dom), Rol.personal), isFalse);
    });

    test('el repartidor nunca cancela', () {
      expect(puedeCancelar(_pedido(EstadoPedido.pendiente, dom), Rol.repartidor), isFalse);
    });
  });

  group('Estados manuales', () {
    test('el personal no pone EN_CAMINO a mano', () {
      final estados = estadosManualesPermitidos(
        _pedido(EstadoPedido.listo, dom),
        Rol.personal,
      );
      expect(estados, isEmpty);
    });

    test('el personal entrega en mostrador un pedido de recogida', () {
      final estados = estadosManualesPermitidos(
        _pedido(EstadoPedido.listo, rec),
        Rol.personal,
      );
      expect(estados, [EstadoPedido.entregado]);
    });

    test('registrarCambio valida y crea el historial', () {
      final p = _pedido(EstadoPedido.pendiente, dom);
      final h = registrarCambio(
        p,
        EstadoPedido.confirmado,
        'u1',
        '  ok  ',
        DateTime.utc(2026),
      );
      expect(h.estadoAnterior, EstadoPedido.pendiente);
      expect(h.estadoNuevo, EstadoPedido.confirmado);
      expect(h.comentario, 'ok');
      expect(
        () => registrarCambio(p, EstadoPedido.entregado, 'u1', '', DateTime.utc(2026)),
        throwsStateError,
      );
    });
  });
}
