import 'package:expendio_dolores/logica/estados_asignacion.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:expendio_dolores/modelos/reparto.dart';
import 'package:flutter_test/flutter_test.dart';

Pedido _pedido(String id, EstadoPedido estado, TipoEntrega tipo) => Pedido(
  id: id,
  folio: id,
  clienteId: 'c1',
  clienteNombre: 'Cliente',
  clienteTelefono: '',
  fecha: DateTime.utc(2026, 11, 24),
  tipoEntrega: tipo,
  detalles: const [],
  costoEnvio: 15,
  estado: estado,
  historial: const [],
);

AsignacionReparto _asig(String pedidoId, EstadoAsignacion estado) =>
    AsignacionReparto(
      id: 'a-$pedidoId',
      pedidoId: pedidoId,
      folio: pedidoId,
      repartidorId: 'r1',
      repartidorNombre: 'Repartidor',
      fechaAsignacion: DateTime.utc(2026, 11, 24),
      fechaEntrega: DateTime.utc(2026, 11, 24),
      estado: estado,
    );

void main() {
  test('transiciones de la asignación', () {
    expect(
      transicionAsignacionValida(EstadoAsignacion.asignada, EstadoAsignacion.enCamino),
      isTrue,
    );
    expect(
      transicionAsignacionValida(EstadoAsignacion.enCamino, EstadoAsignacion.finalizada),
      isTrue,
    );
    expect(
      transicionAsignacionValida(EstadoAsignacion.enCamino, EstadoAsignacion.cancelada),
      isFalse,
    );
    expect(
      transicionAsignacionValida(EstadoAsignacion.finalizada, EstadoAsignacion.asignada),
      isFalse,
    );
  });

  test('solo se modifica una asignación que no ha salido', () {
    expect(puedeModificarAsignacion(_asig('p', EstadoAsignacion.asignada)), isTrue);
    expect(puedeModificarAsignacion(_asig('p', EstadoAsignacion.enCamino)), isFalse);
  });

  test('se inicia la entrega solo con el pedido LISTO', () {
    final a = _asig('p', EstadoAsignacion.asignada);
    expect(
      puedeIniciarEntrega(a, _pedido('p', EstadoPedido.listo, TipoEntrega.domicilio)),
      isTrue,
    );
    expect(
      puedeIniciarEntrega(a, _pedido('p', EstadoPedido.enPreparacion, TipoEntrega.domicilio)),
      isFalse,
    );
  });

  test('resultado → estado del pedido', () {
    expect(estadoPedidoPorResultado(ResultadoEntrega.entregada), EstadoPedido.entregado);
    expect(
      estadoPedidoPorResultado(ResultadoEntrega.rechazada),
      EstadoPedido.entregaIncompleta,
    );
    expect(resultadoRequiereObservacion(ResultadoEntrega.entregada), isFalse);
    expect(resultadoRequiereObservacion(ResultadoEntrega.noEntregada), isTrue);
  });

  test('pedidos por asignar: domicilio, sin asignación vigente', () {
    final pedidos = [
      _pedido('p1', EstadoPedido.confirmado, TipoEntrega.domicilio),
      _pedido('p2', EstadoPedido.listo, TipoEntrega.domicilio),
      _pedido('p3', EstadoPedido.listo, TipoEntrega.recogidaEstablecimiento),
      _pedido('p4', EstadoPedido.pendiente, TipoEntrega.domicilio),
      _pedido('p5', EstadoPedido.listo, TipoEntrega.domicilio),
    ];
    final asignaciones = [
      _asig('p2', EstadoAsignacion.asignada),
      _asig('p5', EstadoAsignacion.cancelada),
    ];
    final ids = pedidosPorAsignar(pedidos, asignaciones).map((p) => p.id);
    expect(ids, ['p1', 'p5']);
    expect(asignacionVigente('p2', asignaciones)?.id, 'a-p2');
    expect(asignacionVigente('p5', asignaciones), isNull);
  });

  test('validar hora real de entrega', () {
    final salida = DateTime.utc(2026, 11, 24, 18);
    final ahora = DateTime.utc(2026, 11, 24, 19);
    expect(validarHoraEntrega(salida, DateTime.utc(2026, 11, 24, 18, 30), ahora), isNull);
    expect(validarHoraEntrega(salida, DateTime.utc(2026, 11, 24, 17), ahora), isNotNull);
    expect(validarHoraEntrega(salida, DateTime.utc(2026, 11, 24, 20), ahora), isNotNull);
  });
}
