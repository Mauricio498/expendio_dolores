import 'package:flutter/material.dart';

import '../../logica/estados_asignacion.dart';
import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/etiquetas_estado.dart';
import '../../widgets/mapa.dart';
import '../../widgets/tema.dart';
import 'cierre_entrega_pantalla.dart';
import 'evidencia_pantalla.dart';
import 'observacion_formulario_pantalla.dart';
import 'registros_entrega.dart';

/// Pedido, destino, fecha de entrega, estado, hora de salida y hora real.
class EntregaDetallePantalla extends StatelessWidget {
  final String asignacionId;
  const EntregaDetallePantalla({super.key, required this.asignacionId});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final a = e.asignacion(asignacionId);
    final p = a == null ? null : e.pedido(a.pedidoId);
    if (a == null || p == null) {
      return Scaffold(appBar: AppBar(), body: const MensajeVacio('Entrega no encontrada.'));
    }
    final enCurso = a.vigente;

    return Scaffold(
      appBar: AppBar(title: Text('Entrega ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.folio,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
              EtiquetaAsignacion(a.estado),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Dato('Cliente', p.clienteNombre),
                  Dato('Destino', p.direccionCopia ?? '—'),
                  Dato('Fecha de entrega', formatoFecha(a.fechaEntrega)),
                  Dato('Estado del pedido', p.estado.etiqueta),
                  Dato('Hora de salida', a.horaSalida == null ? '—' : formatoFechaHora(a.horaSalida!)),
                  Dato('Hora de entrega', a.horaEntrega == null ? '—' : formatoFechaHora(a.horaEntrega!)),
                  if (a.resultado != null) Dato('Resultado', a.resultado!.etiqueta),
                  if (a.observaciones.isNotEmpty) Dato('Indicaciones', a.observaciones),
                  Dato('Productos', '${p.piezas} piezas'),
                ],
              ),
            ),
          ),
          if (p.latitud != null)
            MapaUbicacion(latitud: p.latitud, longitud: p.longitud, alto: 180),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => abrirRuta(
                    context,
                    latitud: p.latitud,
                    longitud: p.longitud,
                    direccion: p.direccionCopia,
                  ),
                  icon: const Icon(Icons.route),
                  label: const Text('Ver ruta'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: enCurso ? () => llamar(context, p.clienteTelefono) : null,
                  icon: const Icon(Icons.call),
                  label: const Text('Llamar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (a.estado == EstadoAsignacion.asignada) ...[
            BotonPrincipal(
              texto: 'Iniciar entrega (EN CAMINO)',
              icono: Icons.two_wheeler,
              onPressed: puedeIniciarEntrega(a, p)
                  ? () => ejecutar(
                      context,
                      () => e.iniciarEntrega(a),
                      exito: 'Hora de salida registrada. ¡Buen viaje!',
                    )
                  : null,
            ),
            if (!puedeIniciarEntrega(a, p))
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Podrás iniciar cuando el expendio marque el pedido como LISTO.',
                  style: TextStyle(color: gris, fontSize: 12),
                ),
              ),
          ],
          if (a.estado == EstadoAsignacion.enCamino)
            BotonPrincipal(
              texto: 'Cerrar entrega',
              icono: Icons.flag_outlined,
              onPressed: () => irA(context, CierreEntregaPantalla(asignacionId: a.id)),
            ),
          if (enCurso) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        irA(context, ObservacionFormularioPantalla(asignacionId: a.id)),
                    icon: const Icon(Icons.report_outlined),
                    label: const Text('Observación'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => irA(context, EvidenciaPantalla(asignacionId: a.id)),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Evidencia'),
                  ),
                ),
              ],
            ),
          ],
          ObservacionesYEvidencias(pedidoId: p.id),
        ],
      ),
    );
  }
}
