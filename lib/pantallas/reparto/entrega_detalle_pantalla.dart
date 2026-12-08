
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

/// Pantalla principal del repartidor para consultar y gestionar una entrega.
/// Muestra los datos del pedido, su destino y las acciones disponibles
/// según el estado en el que se encuentre la asignación.
class EntregaDetallePantalla extends StatelessWidget {
  // Identificador de la asignación que se desea consultar.
  final String asignacionId;

  const EntregaDetallePantalla({super.key, required this.asignacionId});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);

    // Recupera la asignación y, a partir de ella, el pedido relacionado.
    final a = e.asignacion(asignacionId);
    final p = a == null ? null : e.pedido(a.pedidoId);

    // Comprueba que ambos registros existan antes de mostrar la información.
    if (a == null || p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('Entrega no encontrada.'),
      );
    }

    // Indica si la asignación todavía se encuentra en proceso.
    final enCurso = a.vigente;

    return Scaffold(
      appBar: AppBar(title: Text('Entrega ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Muestra el folio y el estado actual de la asignación.
          Row(
            children: [
              Expanded(
                child: Text(
                  a.folio,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              EtiquetaAsignacion(a.estado),
            ],
          ),

          const SizedBox(height: 8),

          // Presenta la información necesaria para realizar la entrega.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Dato('Cliente', p.clienteNombre),
                  Dato('Destino', p.direccionCopia ?? '—'),
                  Dato('Fecha de entrega', formatoFecha(a.fechaEntrega)),
                  Dato('Estado del pedido', p.estado.etiqueta),
                  Dato(
                    'Hora de salida',
                    a.horaSalida == null
                        ? '—'
                        : formatoFechaHora(a.horaSalida!),
                  ),
                  Dato(
                    'Hora de entrega',
                    a.horaEntrega == null
                        ? '—'
                        : formatoFechaHora(a.horaEntrega!),
                  ),
                  if (a.resultado != null)
                    Dato('Resultado', a.resultado!.etiqueta),
                  if (a.observaciones.isNotEmpty)
                    Dato('Indicaciones', a.observaciones),
                  Dato('Productos', '${p.piezas} piezas'),
                ],
              ),
            ),
          ),

          // Si existen coordenadas, muestra el destino en el mapa.
          if (p.latitud != null)
            MapaUbicacion(
              latitud: p.latitud,
              longitud: p.longitud,
              alto: 180,
            ),

          const SizedBox(height: 8),

          // Permite abrir una aplicación externa para consultar la ruta.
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

              // Permite comunicarse con el cliente mientras la entrega está activa.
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

          // Si la asignación está pendiente, se muestra la opción para iniciar.
          if (a.estado == EstadoAsignacion.asignada) ...[
            BotonPrincipal(
              texto: 'Iniciar entrega (EN CAMINO)',
              icono: Icons.two_wheeler,

              // El inicio depende de que el pedido esté listo para salir.
              onPressed: puedeIniciarEntrega(a, p)
                  ? () => ejecutar(
                        context,
                        () => e.iniciarEntrega(a),
                        exito: 'Hora de salida registrada. ¡Buen viaje!',
                      )
                  : null,
            ),

            // Explica por qué todavía no se puede iniciar el recorrido.
            if (!puedeIniciarEntrega(a, p))
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Podrás iniciar cuando el expendio marque el pedido como LISTO.',
                  style: TextStyle(color: gris, fontSize: 12),
                ),
              ),
          ],

          // Cuando el pedido está en camino, se habilita el cierre de entrega.
          if (a.estado == EstadoAsignacion.enCamino)
            BotonPrincipal(
              texto: 'Cerrar entrega',
              icono: Icons.flag_outlined,
              onPressed: () => irA(
                context,
                CierreEntregaPantalla(asignacionId: a.id),
              ),
            ),

          // Mientras la asignación siga activa, se pueden registrar incidencias.
          if (enCurso) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    // Abre el formulario para registrar una situación particular.
                    onPressed: () => irA(
                      context,
                      ObservacionFormularioPantalla(asignacionId: a.id),
                    ),
                    icon: const Icon(Icons.report_outlined),
                    label: const Text('Observación'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    // Abre el formulario para adjuntar evidencia fotográfica.
                    onPressed: () => irA(
                      context,
                      EvidenciaPantalla(asignacionId: a.id),
                    ),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Evidencia'),
                  ),
                ),
              ],
            ),
          ],

          // Muestra las observaciones y evidencias registradas para el pedido.
          ObservacionesYEvidencias(pedidoId: p.id),
        ],
      ),
    );
  }
}
