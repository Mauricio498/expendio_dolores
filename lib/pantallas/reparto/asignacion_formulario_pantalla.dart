import 'package:flutter/material.dart';

import '../../logica/estados_asignacion.dart';
import '../../logica/fechas.dart';
import '../../modelos/usuario.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';

/// Elegir repartidor, fecha de entrega y observaciones.
/// Sin [asignacionId] = asignar; con él = cambiar o cancelar.
class AsignacionFormularioPantalla extends StatefulWidget {
  final String pedidoId;
  final String? asignacionId;
  const AsignacionFormularioPantalla({
    super.key,
    required this.pedidoId,
    this.asignacionId,
  });

  @override
  State<AsignacionFormularioPantalla> createState() =>
      _AsignacionFormularioPantallaState();
}

class _AsignacionFormularioPantallaState
    extends State<AsignacionFormularioPantalla> {
  String? _repartidorId;
  DateTime _fecha = ahoraUtc();
  final _observaciones = TextEditingController();
  bool _iniciado = false;

  @override
  void dispose() {
    _observaciones.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final local = aHoraLocal(_fecha);
    final hoy = aHoraLocal(ahoraUtc());
    final r = await showDatePicker(
      context: context,
      initialDate: DateTime(local.year, local.month, local.day),
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year, hoy.month, hoy.day).add(const Duration(days: 14)),
    );
    if (r != null) {
      setState(() => _fecha = utcDesdeHoraLocal(r.year, r.month, r.day, 12, 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final pedido = e.pedido(widget.pedidoId);
    final asig = widget.asignacionId == null
        ? null
        : e.asignacion(widget.asignacionId!);
    if (!_iniciado && asig != null) {
      _iniciado = true;
      _repartidorId = asig.repartidorId;
      _fecha = asig.fechaEntrega;
      _observaciones.text = asig.observaciones;
    }
    if (pedido == null) {
      return Scaffold(appBar: AppBar(), body: const MensajeVacio('Pedido no encontrado.'));
    }
    final repartidores = e.repartidoresActivos;
    Usuario? elegido;
    for (final r in repartidores) {
      if (r.id == _repartidorId) elegido = r;
    }
    final modificable = asig == null || puedeModificarAsignacion(asig);

    return Scaffold(
      appBar: AppBar(
        title: Text(asig == null ? 'Asignar reparto' : 'Editar asignación'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: azul),
              title: Text('${pedido.folio} · ${pedido.clienteNombre}'),
              subtitle: Text(pedido.direccionCopia ?? ''),
            ),
          ),
          const SizedBox(height: 8),
          if (repartidores.isEmpty)
            const MensajeVacio(
              'No hay repartidores activos. El administrador puede crearlos en Usuarios.',
            )
          else
            DropdownButtonFormField<String>(
              initialValue: elegido?.id,
              decoration: const InputDecoration(labelText: 'Repartidor'),
              items: [
                for (final r in repartidores)
                  DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      '${r.nombre} · ${e.asignaciones.where((a) => a.repartidorId == r.id && a.vigente).length} pendientes',
                    ),
                  ),
              ],
              onChanged: modificable ? (v) => setState(() => _repartidorId = v) : null,
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('Fecha de entrega'),
            subtitle: Text(formatoFecha(_fecha)),
            trailing: const Icon(Icons.edit_calendar),
            onTap: modificable ? _elegirFecha : null,
          ),
          TextField(
            controller: _observaciones,
            enabled: modificable,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Observaciones para el repartidor'),
          ),
          const SizedBox(height: 18),
          BotonPrincipal(
            texto: asig == null ? 'Asignar' : 'Guardar cambio',
            icono: Icons.check,
            onPressed: !modificable || elegido == null
                ? null
                : () async {
                    final ok = await ejecutar(
                      context,
                      () => asig == null
                          ? e.asignarRepartidor(
                              pedido: pedido,
                              repartidor: elegido!,
                              fechaEntrega: _fecha,
                              observaciones: _observaciones.text,
                            )
                          : e.cambiarAsignacion(
                              asignacion: asig,
                              repartidor: elegido!,
                              fechaEntrega: _fecha,
                              observaciones: _observaciones.text,
                            ),
                      exito: 'Asignación guardada.',
                    );
                    if (ok && context.mounted) Navigator.pop(context);
                  },
          ),
          if (asig != null && modificable) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar asignación'),
              onPressed: () async {
                final motivo = await pedirTexto(
                  context,
                  'Cancelar asignación',
                  etiqueta: 'Motivo',
                );
                if (motivo == null || !context.mounted) return;
                final ok = await ejecutar(
                  context,
                  () => e.cancelarAsignacion(asig, motivo),
                  exito: 'Asignación cancelada. El pedido vuelve a "por asignar".',
                );
                if (ok && context.mounted) Navigator.pop(context);
              },
            ),
          ],
          if (!modificable)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'El repartidor ya salió; la asignación no se puede cambiar.',
                style: TextStyle(color: gris),
              ),
            ),
        ],
      ),
    );
  }
}
