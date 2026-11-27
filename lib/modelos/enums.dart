// Catálogos de valores del modelo. Se guardan en la base de datos con
// `.name` (por ejemplo 'enCamino') y se muestran con `.etiqueta`.

/// Convierte el texto guardado en la base de datos al valor del enum.
/// Si el texto no existe, regresa [defecto].
T enumDesde<T extends Enum>(List<T> valores, Object? nombre, T defecto) {
  for (final v in valores) {
    if (v.name == nombre) return v;
  }
  return defecto;
}

enum Rol { cliente, personal, repartidor, administrador }

extension RolTexto on Rol {
  String get etiqueta => switch (this) {
    Rol.cliente => 'Cliente',
    Rol.personal => 'Personal',
    Rol.repartidor => 'Repartidor',
    Rol.administrador => 'Administrador',
  };
}

enum EstadoCuenta { activo, inactivo, suspendido }

extension EstadoCuentaTexto on EstadoCuenta {
  String get etiqueta => switch (this) {
    EstadoCuenta.activo => 'Activo',
    EstadoCuenta.inactivo => 'Inactivo',
    EstadoCuenta.suspendido => 'Suspendido',
  };
}

enum TipoEntrega { domicilio, recogidaEstablecimiento }

extension TipoEntregaTexto on TipoEntrega {
  String get etiqueta => switch (this) {
    TipoEntrega.domicilio => 'A domicilio',
    TipoEntrega.recogidaEstablecimiento => 'Recoger en establecimiento',
  };
}

/// Estados del pedido.
/// - [listo]: preparado y esperando al repartidor o a que el cliente lo recoja.
/// - [entregaIncompleta]: el reparto terminó sin entregar todo el pedido
///   (resultado NO_ENTREGADA, INCOMPLETA o RECHAZADA). Así se separa el
///   estado del pedido del resultado concreto de la entrega.
enum EstadoPedido {
  pendiente,
  confirmado,
  enPreparacion,
  listo,
  enCamino,
  entregado,
  entregaIncompleta,
  cancelado,
}

extension EstadoPedidoTexto on EstadoPedido {
  String get etiqueta => switch (this) {
    EstadoPedido.pendiente => 'Pendiente',
    EstadoPedido.confirmado => 'Confirmado',
    EstadoPedido.enPreparacion => 'En preparación',
    EstadoPedido.listo => 'Listo',
    EstadoPedido.enCamino => 'En camino',
    EstadoPedido.entregado => 'Entregado',
    EstadoPedido.entregaIncompleta => 'Entrega incompleta',
    EstadoPedido.cancelado => 'Cancelado',
  };

  bool get esFinal => const [
    EstadoPedido.entregado,
    EstadoPedido.entregaIncompleta,
    EstadoPedido.cancelado,
  ].contains(this);
}

enum EstadoAsignacion { asignada, enCamino, finalizada, cancelada }

extension EstadoAsignacionTexto on EstadoAsignacion {
  String get etiqueta => switch (this) {
    EstadoAsignacion.asignada => 'Asignada',
    EstadoAsignacion.enCamino => 'En camino',
    EstadoAsignacion.finalizada => 'Finalizada',
    EstadoAsignacion.cancelada => 'Cancelada',
  };
}

enum ResultadoEntrega { entregada, noEntregada, incompleta, rechazada }

extension ResultadoEntregaTexto on ResultadoEntrega {
  String get etiqueta => switch (this) {
    ResultadoEntrega.entregada => 'Entregada',
    ResultadoEntrega.noEntregada => 'No entregada',
    ResultadoEntrega.incompleta => 'Incompleta',
    ResultadoEntrega.rechazada => 'Rechazada',
  };
}

enum TipoObservacion { clienteAusente, direccionIncorrecta, productoDanado, otro }

extension TipoObservacionTexto on TipoObservacion {
  String get etiqueta => switch (this) {
    TipoObservacion.clienteAusente => 'Cliente ausente',
    TipoObservacion.direccionIncorrecta => 'Dirección incorrecta',
    TipoObservacion.productoDanado => 'Producto dañado',
    TipoObservacion.otro => 'Otro',
  };
}

enum TipoNotificacion { pedido, entrega, sistema }

extension TipoNotificacionTexto on TipoNotificacion {
  String get etiqueta => switch (this) {
    TipoNotificacion.pedido => 'Pedido',
    TipoNotificacion.entrega => 'Entrega',
    TipoNotificacion.sistema => 'Sistema',
  };
}
