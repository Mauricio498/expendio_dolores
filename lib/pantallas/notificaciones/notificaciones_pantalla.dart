import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../pedidos/pedido_detalle_pantalla.dart';
import '../reparto/entrega_detalle_pantalla.dart';

/// Tipo, mensaje, fecha y estado de lectura. Las genera la app por eventos
/// del pedido o de la entrega (no hay formulario de creación).
class NotificacionesPantalla extends StatelessWidget {
  const NotificacionesPantalla({super.key});

  IconData _icono(TipoNotificacion t) => switch (t) {
    TipoNotificacion.pedido => Icons.receipt_long_outlined,
    TipoNotificacion.entrega => Icons.local_shipping_outlined,
    TipoNotificacion.sistema => Icons.info_outline,
  };

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final lista = e.notificaciones;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (e.noLeidas > 0)
            TextButton(
              onPressed: () => ejecutar(context, e.marcarTodasLeidas),
              child: const Text('Marcar todas'),
            ),
        ],
      ),
      body: lista.isEmpty
          ? const MensajeVacio('No tienes notificaciones.', icono: Icons.notifications_none)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final n in lista)
                  Card(
                    color: n.leida ? Colors.white : const Color(0xFFEAF2FB),
                    child: ListTile(
                      leading: Icon(_icono(n.tipo), color: n.leida ? gris : azul),
                      title: Text(
                        n.mensaje,
                        style: TextStyle(
                          fontWeight: n.leida ? FontWeight.normal : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${n.tipo.etiqueta} · ${formatoFechaHora(n.fecha)}'
                        '${n.leida ? ' · leída' : ''}',
                      ),
                      trailing: n.leida
                          ? null
                          : IconButton(
                              tooltip: 'Marcar como leída',
                              icon: const Icon(Icons.mark_email_read_outlined),
                              onPressed: () => ejecutar(context, () => e.marcarLeida(n)),
                            ),
                      onTap: n.pedidoId == null
                          ? null
                          : () {
                              e.marcarLeida(n);
                              // El repartidor abre su entrega; los demás, el pedido.
                              final asig = e.asignaciones
                                  .where((a) => a.pedidoId == n.pedidoId && a.repartidorId == e.usuario?.id)
                                  .toList();
                              irA(
                                context,
                                e.usuario?.rol == Rol.repartidor && asig.isNotEmpty
                                    ? EntregaDetallePantalla(asignacionId: asig.last.id)
                                    : PedidoDetallePantalla(pedidoId: n.pedidoId!),
                              );
                            },
                    ),
                  ),
              ],
            ),
    );
  }
}
