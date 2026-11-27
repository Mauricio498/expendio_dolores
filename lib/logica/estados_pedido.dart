import '../modelos/enums.dart';
import '../modelos/pedido.dart';

// Transiciones permitidas del pedido:
//
// PENDIENTE ──► CONFIRMADO ──► EN_PREPARACION ──► LISTO ──► EN_CAMINO ──► ENTREGADO
//     │              │                              │            └──────► ENTREGA_INCOMPLETA
//     └──► CANCELADO ◄┘                              └─► ENTREGADO (solo recogida)

const Map<EstadoPedido, Set<EstadoPedido>> _transiciones = {
  EstadoPedido.pendiente: {EstadoPedido.confirmado, EstadoPedido.cancelado},
  EstadoPedido.confirmado: {EstadoPedido.enPreparacion, EstadoPedido.cancelado},
  EstadoPedido.enPreparacion: {EstadoPedido.listo},
  EstadoPedido.listo: {EstadoPedido.enCamino, EstadoPedido.entregado},
  EstadoPedido.enCamino: {
    EstadoPedido.entregado,
    EstadoPedido.entregaIncompleta,
  },
};

/// ¿Se puede pasar de [de] a [a] para un pedido con ese tipo de entrega?
bool transicionPedidoValida(EstadoPedido de, EstadoPedido a, TipoEntrega tipo) {
  if (!(_transiciones[de]?.contains(a) ?? false)) return false;
  // Desde LISTO: a domicilio sale con el repartidor; en recogida se entrega
  // directamente en el mostrador.
  if (de == EstadoPedido.listo) {
    return tipo == TipoEntrega.domicilio
        ? a == EstadoPedido.enCamino
        : a == EstadoPedido.entregado;
  }
  if (de == EstadoPedido.enCamino) return tipo == TipoEntrega.domicilio;
  return true;
}

/// Estados que un rol puede poner a mano desde la administración de
/// pedidos. Los cambios EN_CAMINO / ENTREGADO a domicilio los hace el
/// repartidor desde su entrega, no desde aquí.
List<EstadoPedido> estadosManualesPermitidos(Pedido pedido, Rol rol) {
  switch (rol) {
    case Rol.cliente:
      return puedeCancelar(pedido, rol) ? [EstadoPedido.cancelado] : [];
    case Rol.repartidor:
      return [];
    case Rol.personal:
    case Rol.administrador:
      return EstadoPedido.values
          .where(
            (e) =>
                transicionPedidoValida(pedido.estado, e, pedido.tipoEntrega) &&
                e != EstadoPedido.enCamino &&
                e != EstadoPedido.entregaIncompleta,
          )
          .toList();
  }
}

/// Reglas de cancelación: el cliente solo cancela mientras está PENDIENTE;
/// el personal y el administrador también pueden cancelar CONFIRMADO.
bool puedeCancelar(Pedido pedido, Rol rol) {
  switch (rol) {
    case Rol.cliente:
      return pedido.estado == EstadoPedido.pendiente;
    case Rol.personal:
    case Rol.administrador:
      return transicionPedidoValida(
        pedido.estado,
        EstadoPedido.cancelado,
        pedido.tipoEntrega,
      );
    case Rol.repartidor:
      return false;
  }
}

/// Crea el renglón del historial y valida la transición.
/// Lanza [StateError] si la transición no está permitida.
HistorialEstado registrarCambio(
  Pedido pedido,
  EstadoPedido nuevo,
  String usuarioId,
  String comentario,
  DateTime fecha,
) {
  if (!transicionPedidoValida(pedido.estado, nuevo, pedido.tipoEntrega)) {
    throw StateError(
      'No se puede pasar de ${pedido.estado.etiqueta} a ${nuevo.etiqueta}.',
    );
  }
  return HistorialEstado(
    estadoAnterior: pedido.estado,
    estadoNuevo: nuevo,
    fecha: fecha,
    usuarioId: usuarioId,
    comentario: comentario.trim(),
  );
}
