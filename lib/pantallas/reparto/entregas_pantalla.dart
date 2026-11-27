import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/etiquetas_estado.dart';
import 'entrega_detalle_pantalla.dart';

/// Entregas del repartidor: ASIGNADA, EN_CAMINO, FINALIZADA o CANCELADA.
class EntregasPantalla extends StatefulWidget {
  const EntregasPantalla({super.key});
  @override
  State<EntregasPantalla> createState() => _EntregasPantallaState();
}

class _EntregasPantallaState extends State<EntregasPantalla> {
  EstadoAsignacion? _filtro;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final lista = e.asignaciones
        .where((a) => _filtro == null || a.estado == _filtro)
        .toList()
      ..sort((a, b) => b.fechaAsignacion.compareTo(a.fechaAsignacion));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Encabezado('Mis entregas', 'Solo ves los pedidos asignados a ti.'),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Todas'),
              selected: _filtro == null,
              onSelected: (_) => setState(() => _filtro = null),
            ),
            for (final s in EstadoAsignacion.values)
              ChoiceChip(
                label: Text(s.etiqueta),
                selected: _filtro == s,
                onSelected: (_) => setState(() => _filtro = s),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (lista.isEmpty)
          const MensajeVacio('Sin entregas en este estado.')
        else
          for (final a in lista)
            Card(
              child: ListTile(
                title: Text(a.folio, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  '${e.pedido(a.pedidoId)?.direccionCopia ?? ''}\n'
                  'Entrega: ${formatoFecha(a.fechaEntrega)}',
                ),
                isThreeLine: true,
                trailing: EtiquetaAsignacion(a.estado),
                onTap: () => irA(context, EntregaDetallePantalla(asignacionId: a.id)),
              ),
            ),
      ],
    );
  }
}
