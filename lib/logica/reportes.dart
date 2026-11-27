import '../modelos/enums.dart';
import '../modelos/pedido.dart';
import '../modelos/reparto.dart';
import 'calculos_pedido.dart';
import 'fechas.dart';

/// Resumen del día para el dashboard del administrador.
class ResumenDia {
  final int pedidos;
  final double ventas;
  final int entregasFinalizadas;
  final int entregasIncompletas;
  final int canceladosDelDia;

  const ResumenDia({
    required this.pedidos,
    required this.ventas,
    required this.entregasFinalizadas,
    required this.entregasIncompletas,
    required this.canceladosDelDia,
  });
}

/// Ventas = total de los pedidos del día que no se cancelaron.
ResumenDia resumenDelDia(
  Iterable<Pedido> pedidos,
  Iterable<AsignacionReparto> asignaciones,
  DateTime hoy,
) {
  final delDia = pedidos.where((p) => mismoDiaLocal(p.fecha, hoy)).toList();
  final vendidos = delDia.where((p) => p.estado != EstadoPedido.cancelado);
  final finalizadasHoy = asignaciones.where(
    (a) =>
        a.estado == EstadoAsignacion.finalizada &&
        a.horaEntrega != null &&
        mismoDiaLocal(a.horaEntrega!, hoy),
  );
  return ResumenDia(
    pedidos: delDia.length,
    ventas: redondear(vendidos.fold<double>(0, (s, p) => s + p.total)),
    entregasFinalizadas: finalizadasHoy
        .where((a) => a.resultado == ResultadoEntrega.entregada)
        .length,
    entregasIncompletas: finalizadasHoy
        .where((a) => a.resultado != ResultadoEntrega.entregada)
        .length,
    canceladosDelDia: delDia.length - vendidos.length,
  );
}
