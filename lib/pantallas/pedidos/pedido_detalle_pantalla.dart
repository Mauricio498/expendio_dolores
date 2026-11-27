import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../logica/estados_asignacion.dart';
import '../../logica/estados_pedido.dart';
import '../../logica/fechas.dart';
import '../../logica/permisos.dart';
import '../../modelos/enums.dart';
import '../../modelos/pedido.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/etiquetas_estado.dart';
import '../../widgets/mapa.dart';
import '../../widgets/tarjeta_pedido.dart';
import '../../widgets/tema.dart';
import '../reparto/asignacion_formulario_pantalla.dart';
import '../reparto/registros_entrega.dart';

/// Detalle y seguimiento: productos, importes, dirección, tipo de entrega,
/// estado, línea de tiempo y acciones permitidas para el rol.
class PedidoDetallePantalla extends StatelessWidget {
  final String pedidoId;
  const PedidoDetallePantalla({super.key, required this.pedidoId});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final p = e.pedido(pedidoId);
    final u = e.usuario;
    if (p == null || u == null || !puedeVerPedido(u, p)) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('No tienes acceso a este pedido.'),
      );
    }
    final esGestion = puedeAsignarReparto(u.rol);
    final asig = asignacionVigente(p.id, e.asignaciones);
    final asignable = esGestion &&
        pedidosPorAsignar([p], e.asignaciones).isNotEmpty;
    final estadosManuales = estadosManualesPermitidos(p, u.rol)
        .where((s) => s != EstadoPedido.cancelado)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('Pedido ${p.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.folio,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
              EtiquetaPedido(p.estado),
            ],
          ),
          Text(formatoFechaHora(p.fecha), style: const TextStyle(color: gris)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Dato('Tipo de entrega', p.tipoEntrega.etiqueta),
                  if (!esGestion && u.rol == Rol.cliente)
                    const SizedBox.shrink()
                  else ...[
                    Dato('Cliente', p.clienteNombre),
                    if (puedeVerDatosDeContacto(u, p))
                      Dato('Teléfono', p.clienteTelefono),
                  ],
                  if (p.tipoEntrega == TipoEntrega.domicilio)
                    Dato('Dirección', p.direccionCopia ?? '—'),
                  if (asig != null) Dato('Repartidor', asig.repartidorNombre),
                ],
              ),
            ),
          ),
          if (p.tipoEntrega == TipoEntrega.domicilio && p.latitud != null)
            MapaUbicacion(latitud: p.latitud, longitud: p.longitud, alto: 160),
          const Seccion('Productos'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final d in p.detalles) _RenglonDetalle(d),
                  const Divider(),
                  Dato('Subtotal', formatearDinero(p.subtotal)),
                  Dato('Envío', formatearDinero(p.costoEnvio)),
                  Dato('Total', formatearDinero(p.total)),
                ],
              ),
            ),
          ),
          const Seccion('Seguimiento'),
          LineaDeTiempo(p.historial),
          if (esGestion) ...[
            ObservacionesYEvidencias(pedidoId: p.id),
          ],
          const SizedBox(height: 12),
          // ----- Acciones según rol y estado -----
          for (final s in estadosManuales)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BotonPrincipal(
                texto: 'Marcar como ${s.etiqueta.toLowerCase()}',
                icono: Icons.update,
                onPressed: () async {
                  final comentario = await pedirTexto(
                    context,
                    'Cambiar a ${s.etiqueta}',
                    etiqueta: 'Comentario para el historial',
                  );
                  if (comentario == null || !context.mounted) return;
                  await ejecutar(
                    context,
                    () => e.cambiarEstadoPedido(p, s, comentario),
                    exito: 'Estado actualizado.',
                  );
                },
              ),
            ),
          if (asignable)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () =>
                    irA(context, AsignacionFormularioPantalla(pedidoId: p.id)),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Asignar repartidor'),
              ),
            ),
          if (esGestion && asig != null && puedeModificarAsignacion(asig))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () => irA(
                  context,
                  AsignacionFormularioPantalla(pedidoId: p.id, asignacionId: asig.id),
                ),
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Cambiar o cancelar asignación'),
              ),
            ),
          if (puedeCancelar(p, u.rol))
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                final motivo = await pedirTexto(
                  context,
                  'Cancelar pedido',
                  etiqueta: 'Motivo de la cancelación',
                );
                if (motivo == null || !context.mounted) return;
                await ejecutar(
                  context,
                  () => e.cancelarPedido(p, motivo),
                  exito: 'Pedido cancelado.',
                );
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar pedido'),
            )
          else if (u.rol == Rol.cliente && !p.estado.esFinal)
            const Text(
              'Ya no puedes cancelar: el expendio confirmó tu pedido.',
              textAlign: TextAlign.center,
              style: TextStyle(color: gris, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

class _RenglonDetalle extends StatelessWidget {
  final DetallePedido d;
  const _RenglonDetalle(this.d);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text('${d.cantidad} ×', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(d.nombre),
              Text(
                '${formatearDinero(d.precioUnitario)} c/u',
                style: const TextStyle(fontSize: 11, color: gris),
              ),
            ],
          ),
        ),
        Text(formatearDinero(d.importe), style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
