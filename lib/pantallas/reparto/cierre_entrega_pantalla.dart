import 'package:flutter/material.dart';

import '../../logica/estados_asignacion.dart';
import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';

/// Resultado: ENTREGADA, NO_ENTREGADA, INCOMPLETA o RECHAZADA, hora real
/// de entrega y observaciones (obligatorias si no se entregó completo).
class CierreEntregaPantalla extends StatefulWidget {
  final String asignacionId;
  const CierreEntregaPantalla({super.key, required this.asignacionId});

  @override
  State<CierreEntregaPantalla> createState() => _CierreEntregaPantallaState();
}

class _CierreEntregaPantallaState extends State<CierreEntregaPantalla> {
  ResultadoEntrega _resultado = ResultadoEntrega.entregada;
  DateTime _hora = ahoraUtc();
  final _comentario = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  Future<void> _elegirHora() async {
    final local = aHoraLocal(_hora);
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: local.hour, minute: local.minute),
    );
    if (t != null) {
      setState(
        () => _hora = utcDesdeHoraLocal(local.year, local.month, local.day, t.hour, t.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final a = e.asignacion(widget.asignacionId);
    if (a == null) {
      return Scaffold(appBar: AppBar(), body: const MensajeVacio('Entrega no encontrada.'));
    }
    final requiereObs = resultadoRequiereObservacion(_resultado);

    return Scaffold(
      appBar: AppBar(title: Text('Cerrar entrega ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Seccion('Resultado'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final r in ResultadoEntrega.values)
                ChoiceChip(
                  label: Text(r.etiqueta),
                  selected: _resultado == r,
                  onSelected: (_) => setState(() => _resultado = r),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            requiereObs
                ? 'El pedido quedará como ENTREGA INCOMPLETA. Explica qué pasó.'
                : 'El pedido quedará como ENTREGADO.',
            style: const TextStyle(color: gris, fontSize: 12),
          ),
          const Seccion('Hora real de entrega'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(formatoFechaHora(_hora)),
            subtitle: a.horaSalida == null
                ? null
                : Text('Salida: ${formatoHora(a.horaSalida!)}'),
            trailing: const Icon(Icons.edit),
            onTap: _elegirHora,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comentario,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: requiereObs ? 'Observaciones (obligatorias)' : 'Observaciones (opcional)',
              helperText: e.observacionesDe(a.pedidoId).isNotEmpty
                  ? 'Ya registraste ${e.observacionesDe(a.pedidoId).length} observación(es).'
                  : null,
            ),
          ),
          const SizedBox(height: 18),
          BotonPrincipal(
            texto: 'Finalizar entrega',
            icono: Icons.task_alt,
            cargando: _enviando,
            onPressed: () async {
              setState(() => _enviando = true);
              final ok = await ejecutar(
                context,
                () => e.cerrarEntrega(
                  asignacion: a,
                  resultado: _resultado,
                  horaEntrega: _hora,
                  comentario: _comentario.text,
                ),
                exito: 'Entrega finalizada.',
              );
              if (!context.mounted) return;
              setState(() => _enviando = false);
              if (ok) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
