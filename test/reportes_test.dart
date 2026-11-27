import 'package:expendio_dolores/logica/reportes.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:expendio_dolores/modelos/reparto.dart';
import 'package:flutter_test/flutter_test.dart';

Pedido _pedido(String id, EstadoPedido e, DateTime f, double precio) => Pedido(
  id: id,
  folio: id,
  clienteId: 'c',
  clienteNombre: 'C',
  clienteTelefono: '',
  fecha: f,
  tipoEntrega: TipoEntrega.recogidaEstablecimiento,
  detalles: [
    DetallePedido(
      productoId: 'x',
      nombre: 'x',
      precioUnitario: precio,
      cantidad: 1,
    ),
  ],
  costoEnvio: 0,
  estado: e,
  historial: const [],
);

AsignacionReparto _asig(ResultadoEntrega r, DateTime hora) => AsignacionReparto(
  id: 'a',
  pedidoId: 'p',
  folio: 'p',
  repartidorId: 'r',
  repartidorNombre: 'R',
  fechaAsignacion: hora,
  fechaEntrega: hora,
  estado: EstadoAsignacion.finalizada,
  horaEntrega: hora,
  resultado: r,
);

void main() {
  test('resumen del día', () {
    final hoy = DateTime.utc(2026, 11, 24, 18);
    final r = resumenDelDia(
      [
        _pedido('a', EstadoPedido.entregado, hoy, 100),
        _pedido('b', EstadoPedido.cancelado, hoy, 50),
        _pedido('c', EstadoPedido.pendiente, hoy, 20.5),
        _pedido('d', EstadoPedido.entregado, DateTime.utc(2026, 11, 20), 999),
      ],
      [
        _asig(ResultadoEntrega.entregada, hoy),
        _asig(ResultadoEntrega.rechazada, hoy),
        _asig(ResultadoEntrega.entregada, DateTime.utc(2026, 11, 1)),
      ],
      hoy,
    );
    expect(r.pedidos, 3);
    expect(r.ventas, 120.5);
    expect(r.canceladosDelDia, 1);
    expect(r.entregasFinalizadas, 1);
    expect(r.entregasIncompletas, 1);
  });
}
