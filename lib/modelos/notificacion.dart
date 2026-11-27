import 'conversion.dart';
import 'enums.dart';

/// Aviso generado por un evento del pedido o de la entrega.
class Notificacion {
  final String id;
  final String usuarioId;
  final TipoNotificacion tipo;
  final String mensaje;
  final String? pedidoId;
  final DateTime fecha;
  final bool leida;

  const Notificacion({
    required this.id,
    required this.usuarioId,
    required this.tipo,
    required this.mensaje,
    required this.fecha,
    this.pedidoId,
    this.leida = false,
  });

  Map<String, dynamic> toMap() => {
    'usuarioId': usuarioId,
    'tipo': tipo.name,
    'mensaje': mensaje,
    'pedidoId': pedidoId,
    'fecha': fechaAMapa(fecha),
    'leida': leida,
  };

  factory Notificacion.fromMap(String id, Map<String, dynamic> m) =>
      Notificacion(
        id: id,
        usuarioId: textoDesde(m['usuarioId']),
        tipo: enumDesde(
          TipoNotificacion.values,
          m['tipo'],
          TipoNotificacion.sistema,
        ),
        mensaje: textoDesde(m['mensaje']),
        pedidoId: m['pedidoId'] as String?,
        fecha: fechaDesde(m['fecha']) ?? DateTime.now().toUtc(),
        leida: m['leida'] == true,
      );
}
