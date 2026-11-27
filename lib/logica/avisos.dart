import '../modelos/notificacion.dart';

// Reglas para mostrar avisos en la barra de notificaciones del teléfono.

/// Notificaciones que todavía no se han avisado y no están leídas.
List<Notificacion> notificacionesPorAvisar(
  Iterable<Notificacion> actuales,
  Set<String> yaAvisadas,
) => actuales.where((n) => !n.leida && !yaAvisadas.contains(n.id)).toList();

/// El plugin pide un id entero (no negativo) para cada aviso.
int idAviso(String notificacionId) => notificacionId.hashCode & 0x7fffffff;