import '../modelos/enums.dart';
import '../modelos/pedido.dart';
import '../modelos/reparto.dart';

// Asignación: ASIGNADA ──► EN_CAMINO ──► FINALIZADA
//                 └──► CANCELADA

const Map<EstadoAsignacion, Set<EstadoAsignacion>> _transiciones = {
  EstadoAsignacion.asignada: {
    EstadoAsignacion.enCamino,
    EstadoAsignacion.cancelada,
  },
  EstadoAsignacion.enCamino: {EstadoAsignacion.finalizada},
};

bool transicionAsignacionValida(EstadoAsignacion de, EstadoAsignacion a) =>
    _transiciones[de]?.contains(a) ?? false;

/// Solo se cambia de repartidor o se cancela antes de que salga.
bool puedeModificarAsignacion(AsignacionReparto a) =>
    a.estado == EstadoAsignacion.asignada;

/// El repartidor inicia cuando el pedido ya está LISTO.
bool puedeIniciarEntrega(AsignacionReparto a, Pedido p) =>
    a.estado == EstadoAsignacion.asignada && p.estado == EstadoPedido.listo;

bool puedeCerrarEntrega(AsignacionReparto a) =>
    a.estado == EstadoAsignacion.enCamino;

/// Resultado de la entrega → estado final del pedido.
EstadoPedido estadoPedidoPorResultado(ResultadoEntrega r) =>
    r == ResultadoEntrega.entregada
    ? EstadoPedido.entregado
    : EstadoPedido.entregaIncompleta;

/// Si no se entregó completo, se exige una observación.
bool resultadoRequiereObservacion(ResultadoEntrega r) =>
    r != ResultadoEntrega.entregada;

/// Pedidos a domicilio que todavía no tienen una asignación vigente.
List<Pedido> pedidosPorAsignar(
  Iterable<Pedido> pedidos,
  Iterable<AsignacionReparto> asignaciones,
) {
  final conAsignacion = asignaciones
      .where((a) => a.vigente)
      .map((a) => a.pedidoId)
      .toSet();
  const estadosAsignables = {
    EstadoPedido.confirmado,
    EstadoPedido.enPreparacion,
    EstadoPedido.listo,
  };
  return pedidos
      .where(
        (p) =>
            p.tipoEntrega == TipoEntrega.domicilio &&
            estadosAsignables.contains(p.estado) &&
            !conAsignacion.contains(p.id),
      )
      .toList();
}

/// Asignación vigente de un pedido, si existe.
AsignacionReparto? asignacionVigente(
  String pedidoId,
  Iterable<AsignacionReparto> asignaciones,
) {
  for (final a in asignaciones) {
    if (a.pedidoId == pedidoId && a.vigente) return a;
  }
  return null;
}

/// La hora real de entrega no puede ser antes de la salida ni en el futuro.
String? validarHoraEntrega(DateTime? salida, DateTime entrega, DateTime ahora) {
  if (entrega.isAfter(ahora.add(const Duration(minutes: 1)))) {
    return 'La hora de entrega no puede estar en el futuro.';
  }
  if (salida != null && entrega.isBefore(salida)) {
    return 'La hora de entrega es anterior a la hora de salida.';
  }
  return null;
}
