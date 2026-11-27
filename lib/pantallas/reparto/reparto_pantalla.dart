import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../logica/estados_asignacion.dart';
import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/etiquetas_estado.dart';
import '../pedidos/pedido_detalle_pantalla.dart';
import 'asignacion_formulario_pantalla.dart';

/// Asignaciones de reparto (Personal autorizado o Administrador):
/// pedidos a domicilio por asignar y asignaciones existentes.
class RepartoPantalla extends StatelessWidget {
  final bool conBarra;
  const RepartoPantalla({super.key, this.conBarra = false});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final porAsignar = pedidosPorAsignar(e.pedidos, e.asignaciones);
    final asignaciones = [...e.asignaciones]
      ..sort((a, b) => b.fechaAsignacion.compareTo(a.fechaAsignacion));

    final contenido = Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: 'Por asignar (${porAsignar.length})'),
            const Tab(text: 'Asignaciones'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              porAsignar.isEmpty
                  ? const MensajeVacio(
                      'No hay pedidos a domicilio pendientes de asignación.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final p in porAsignar)
                          Card(
                            child: ListTile(
                              title: Text(
                                '${p.folio} · ${p.clienteNombre}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${p.direccionCopia ?? ''}\n'
                                '${p.estado.etiqueta} · ${formatearDinero(p.total)}',
                              ),
                              isThreeLine: true,
                              trailing: FilledButton(
                                onPressed: () => irA(
                                  context,
                                  AsignacionFormularioPantalla(pedidoId: p.id),
                                ),
                                child: const Text('Asignar'),
                              ),
                              onTap: () => irA(
                                context,
                                PedidoDetallePantalla(pedidoId: p.id),
                              ),
                            ),
                          ),
                      ],
                    ),
              asignaciones.isEmpty
                  ? const MensajeVacio('Todavía no hay asignaciones.')
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final a in asignaciones)
                          Card(
                            child: ListTile(
                              title: Text(
                                '${a.folio} · ${a.repartidorNombre}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                'Entrega: ${formatoFecha(a.fechaEntrega)}'
                                '${a.resultado == null ? '' : ' · ${a.resultado!.etiqueta}'}',
                              ),
                              trailing: EtiquetaAsignacion(a.estado),
                              onTap: () => irA(
                                context,
                                puedeModificarAsignacion(a)
                                    ? AsignacionFormularioPantalla(
                                        pedidoId: a.pedidoId,
                                        asignacionId: a.id,
                                      )
                                    : PedidoDetallePantalla(pedidoId: a.pedidoId),
                              ),
                            ),
                          ),
                      ],
                    ),
            ],
          ),
        ),
      ],
    );

    return DefaultTabController(
      length: 2,
      child: conBarra
          ? Scaffold(
              appBar: AppBar(title: const Text('Asignaciones de reparto')),
              body: contenido,
            )
          : contenido,
    );
  }
}
