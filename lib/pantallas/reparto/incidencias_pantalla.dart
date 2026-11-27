import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../pedidos/pedido_detalle_pantalla.dart';

/// Incidencias y reportes (Administrador): entregas que no se completaron
/// y observaciones registradas por los repartidores.
class IncidenciasPantalla extends StatelessWidget {
  const IncidenciasPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final fallidas = e.asignaciones
        .where((a) => a.resultado != null && a.resultado != ResultadoEntrega.entregada)
        .toList()
      ..sort((a, b) => (b.horaEntrega ?? b.fechaAsignacion)
          .compareTo(a.horaEntrega ?? a.fechaAsignacion));
    final obs = [...e.observaciones]..sort((a, b) => b.fecha.compareTo(a.fecha));

    final porTipo = <TipoObservacion, int>{};
    for (final o in obs) {
      porTipo[o.tipo] = (porTipo[o.tipo] ?? 0) + 1;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Encabezado('Incidencias y reportes', 'Entregas con problema y observaciones.'),
        RejillaMetricas([
          Metrica('Entregas no completadas', '${fallidas.length}', Icons.report_problem_outlined, color: Colors.orange),
          Metrica('Observaciones', '${obs.length}', Icons.report_outlined),
          for (final t in TipoObservacion.values)
            Metrica(t.etiqueta, '${porTipo[t] ?? 0}', Icons.label_outline, color: Colors.blueGrey),
        ]),
        const Seccion('Entregas no completadas'),
        if (fallidas.isEmpty)
          const MensajeVacio('Sin entregas fallidas.')
        else
          for (final a in fallidas)
            Card(
              child: ListTile(
                title: Text('${a.folio} · ${a.resultado!.etiqueta}'),
                subtitle: Text(
                  '${a.repartidorNombre}'
                  '${a.horaEntrega == null ? '' : ' · ${formatoFechaHora(a.horaEntrega!)}'}'
                  '${a.comentarioCierre.isEmpty ? '' : '\n${a.comentarioCierre}'}',
                ),
                onTap: () => irA(context, PedidoDetallePantalla(pedidoId: a.pedidoId)),
              ),
            ),
        const Seccion('Observaciones recientes'),
        if (obs.isEmpty)
          const MensajeVacio('Sin observaciones.')
        else
          for (final o in obs.take(30))
            Card(
              child: ListTile(
                leading: const Icon(Icons.report_outlined, color: Colors.orange),
                title: Text(o.tipo.etiqueta),
                subtitle: Text('${o.descripcion}\n${formatoFechaHora(o.fecha)}'),
                isThreeLine: true,
                onTap: () => irA(context, PedidoDetallePantalla(pedidoId: o.pedidoId)),
              ),
            ),
      ],
    );
  }
}
