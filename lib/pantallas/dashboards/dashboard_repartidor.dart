import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../modelos/reparto.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/etiquetas_estado.dart';
import '../../widgets/mapa.dart';
import '../reparto/entrega_detalle_pantalla.dart';

class DashboardRepartidor extends StatelessWidget {
  const DashboardRepartidor({super.key});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final ahora = ahoraUtc();
    final vigentes = e.asignaciones.where((a) => a.vigente).toList()
      ..sort((a, b) => a.fechaEntrega.compareTo(b.fechaEntrega));
    final finalizadasHoy = e.asignaciones
        .where(
          (a) =>
              a.estado == EstadoAsignacion.finalizada &&
              a.horaEntrega != null &&
              mismoDiaLocal(a.horaEntrega!, ahora),
        )
        .toList();
    final enCamino = vigentes
        .where((a) => a.estado == EstadoAsignacion.enCamino)
        .toList();

    Widget tarjeta(AsignacionReparto a) {
      final p = e.pedido(a.pedidoId);
      return Card(
        child: ListTile(
          title: Text(
            a.folio,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            '${p?.direccionCopia ?? 'Sin dirección'}\n'
            'Entrega: ${formatoFecha(a.fechaEntrega)}'
            '${a.resultado == null ? '' : ' · ${a.resultado!.etiqueta}'}',
          ),
          isThreeLine: true,
          trailing: EtiquetaAsignacion(a.estado),
          onTap: () =>
              irA(context, EntregaDetallePantalla(asignacionId: a.id)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Encabezado('Mis entregas de hoy', 'Inicia, actualiza y cierra tus entregas.'),
        RejillaMetricas([
          Metrica('Asignadas', '${vigentes.length - enCamino.length}', Icons.assignment_outlined),
          Metrica('En camino', '${enCamino.length}', Icons.two_wheeler, color: Colors.purple),
          Metrica('Finalizadas hoy', '${finalizadasHoy.length}', Icons.task_alt, color: Colors.green),
          Metrica(
            'Con incidencia hoy',
            '${finalizadasHoy.where((a) => a.resultado != ResultadoEntrega.entregada).length}',
            Icons.report_problem_outlined,
            color: Colors.orange,
          ),
        ]),
        if (vigentes.isNotEmpty) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.route_outlined),
            label: Text('Ruta a la siguiente entrega (${vigentes.first.folio})'),
            onPressed: () {
              final p = e.pedido(vigentes.first.pedidoId);
              abrirRuta(
                context,
                latitud: p?.latitud,
                longitud: p?.longitud,
                direccion: p?.direccionCopia,
              );
            },
          ),
        ],
        const Seccion('Entregas asignadas'),
        if (vigentes.isEmpty)
          const MensajeVacio('No tienes entregas pendientes.')
        else
          for (final a in vigentes) tarjeta(a),
        const Seccion('Finalizadas hoy'),
        if (finalizadasHoy.isEmpty)
          const MensajeVacio('Aún no finalizas entregas hoy.')
        else
          for (final a in finalizadasHoy) tarjeta(a),
      ],
    );
  }
}
