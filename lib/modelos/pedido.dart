import '../logica/calculos_pedido.dart';
import 'conversion.dart';
import 'enums.dart';

/// Renglón del pedido. [precioUnitario] es el precio vigente al confirmar,
/// así un cambio de precio posterior no altera pedidos anteriores.
class DetallePedido {
  final String productoId;
  final String nombre;
  final double precioUnitario;
  final int cantidad;

  const DetallePedido({
    required this.productoId,
    required this.nombre,
    required this.precioUnitario,
    required this.cantidad,
  });

  double get importe => calcularImporte(precioUnitario, cantidad);

  Map<String, dynamic> toMap() => {
    'productoId': productoId,
    'nombre': nombre,
    'precioUnitario': precioUnitario,
    'cantidad': cantidad,
  };

  factory DetallePedido.fromMap(Map<String, dynamic> m) => DetallePedido(
    productoId: textoDesde(m['productoId']),
    nombre: textoDesde(m['nombre']),
    precioUnitario: numeroDesde(m['precioUnitario']),
    cantidad: (m['cantidad'] as num?)?.toInt() ?? 0,
  );
}

/// Un cambio de estado del pedido (línea de tiempo).
class HistorialEstado {
  final EstadoPedido? estadoAnterior;
  final EstadoPedido estadoNuevo;
  final DateTime fecha;
  final String usuarioId;
  final String comentario;

  const HistorialEstado({
    required this.estadoAnterior,
    required this.estadoNuevo,
    required this.fecha,
    required this.usuarioId,
    this.comentario = '',
  });

  Map<String, dynamic> toMap() => {
    'estadoAnterior': estadoAnterior?.name,
    'estadoNuevo': estadoNuevo.name,
    'fecha': fechaAMapa(fecha),
    'usuarioId': usuarioId,
    'comentario': comentario,
  };

  factory HistorialEstado.fromMap(Map<String, dynamic> m) => HistorialEstado(
    estadoAnterior: m['estadoAnterior'] == null
        ? null
        : enumDesde(
            EstadoPedido.values,
            m['estadoAnterior'],
            EstadoPedido.pendiente,
          ),
    estadoNuevo: enumDesde(
      EstadoPedido.values,
      m['estadoNuevo'],
      EstadoPedido.pendiente,
    ),
    fecha: fechaDesde(m['fecha']) ?? DateTime.now().toUtc(),
    usuarioId: textoDesde(m['usuarioId']),
    comentario: textoDesde(m['comentario']),
  );
}

/// Pedido de un cliente. [direccionCopia] guarda el texto de la dirección
/// usada, como copia histórica (si el cliente la edita después, el pedido
/// conserva la original).
class Pedido {
  final String id;
  final String folio;
  final String clienteId;
  final String clienteNombre;
  final String clienteTelefono;
  final DateTime fecha;
  final TipoEntrega tipoEntrega;
  final String? direccionId;
  final String? direccionCopia;
  final double? latitud;
  final double? longitud;
  final List<DetallePedido> detalles;
  final double costoEnvio;
  final EstadoPedido estado;
  final List<HistorialEstado> historial;

  /// Repartidor con la asignación vigente (sirve para las reglas de
  /// seguridad: el repartidor solo lee los pedidos que tiene asignados).
  final String? repartidorId;

  const Pedido({
    required this.id,
    required this.folio,
    required this.clienteId,
    required this.clienteNombre,
    required this.clienteTelefono,
    required this.fecha,
    required this.tipoEntrega,
    required this.detalles,
    required this.costoEnvio,
    required this.estado,
    required this.historial,
    this.direccionId,
    this.direccionCopia,
    this.latitud,
    this.longitud,
    this.repartidorId,
  });

  double get subtotal => calcularSubtotal(detalles);
  double get total => calcularTotal(subtotal, costoEnvio);
  int get piezas => detalles.fold(0, (s, d) => s + d.cantidad);

  Pedido copyWith({
    EstadoPedido? estado,
    List<HistorialEstado>? historial,
    String? repartidorId,
    bool quitarRepartidor = false,
  }) => Pedido(
    id: id,
    folio: folio,
    clienteId: clienteId,
    clienteNombre: clienteNombre,
    clienteTelefono: clienteTelefono,
    fecha: fecha,
    tipoEntrega: tipoEntrega,
    direccionId: direccionId,
    direccionCopia: direccionCopia,
    latitud: latitud,
    longitud: longitud,
    detalles: detalles,
    costoEnvio: costoEnvio,
    estado: estado ?? this.estado,
    historial: historial ?? this.historial,
    repartidorId: quitarRepartidor ? null : (repartidorId ?? this.repartidorId),
  );

  Map<String, dynamic> toMap() => {
    'folio': folio,
    'clienteId': clienteId,
    'clienteNombre': clienteNombre,
    'clienteTelefono': clienteTelefono,
    'fecha': fechaAMapa(fecha),
    'tipoEntrega': tipoEntrega.name,
    'direccionId': direccionId,
    'direccionCopia': direccionCopia,
    'latitud': latitud,
    'longitud': longitud,
    'detalles': detalles.map((d) => d.toMap()).toList(),
    'costoEnvio': costoEnvio,
    // Se guardan también para reportes; siempre se recalculan con la misma
    // fórmula (calculos_pedido.dart).
    'subtotal': subtotal,
    'total': total,
    'estado': estado.name,
    'historial': historial.map((h) => h.toMap()).toList(),
    'repartidorId': repartidorId,
  };

  factory Pedido.fromMap(String id, Map<String, dynamic> m) => Pedido(
    id: id,
    folio: textoDesde(m['folio']),
    clienteId: textoDesde(m['clienteId']),
    clienteNombre: textoDesde(m['clienteNombre']),
    clienteTelefono: textoDesde(m['clienteTelefono']),
    fecha: fechaDesde(m['fecha']) ?? DateTime.now().toUtc(),
    tipoEntrega: enumDesde(
      TipoEntrega.values,
      m['tipoEntrega'],
      TipoEntrega.recogidaEstablecimiento,
    ),
    direccionId: m['direccionId'] as String?,
    direccionCopia: m['direccionCopia'] as String?,
    latitud: (m['latitud'] as num?)?.toDouble(),
    longitud: (m['longitud'] as num?)?.toDouble(),
    detalles: ((m['detalles'] as List?) ?? const [])
        .map((d) => DetallePedido.fromMap(Map<String, dynamic>.from(d as Map)))
        .toList(),
    costoEnvio: numeroDesde(m['costoEnvio']),
    estado: enumDesde(EstadoPedido.values, m['estado'], EstadoPedido.pendiente),
    historial: ((m['historial'] as List?) ?? const [])
        .map(
          (h) => HistorialEstado.fromMap(Map<String, dynamic>.from(h as Map)),
        )
        .toList(),
    repartidorId: m['repartidorId'] as String?,
  );
}

/// Carrito del usuario: productoId -> cantidad.
class Carrito {
  final String usuarioId;
  final Map<String, int> items;

  const Carrito({required this.usuarioId, this.items = const {}});

  int get piezas => items.values.fold(0, (a, b) => a + b);

  Map<String, dynamic> toMap() => {'usuarioId': usuarioId, 'items': items};

  factory Carrito.fromMap(String id, Map<String, dynamic> m) => Carrito(
    usuarioId: id,
    items: ((m['items'] as Map?) ?? const {}).map(
      (k, v) => MapEntry(k as String, (v as num).toInt()),
    ),
  );
}
