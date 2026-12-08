
import 'package:flutter/material.dart';

import '../../logica/estados_asignacion.dart';
import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';

/// Pantalla para registrar el resultado final de una entrega.
/// Permite indicar si se completó, si fue incompleta, rechazada
/// o si no pudo realizarse, además de registrar la hora y los comentarios.
class CierreEntregaPantalla extends StatefulWidget {
  // Identifica la asignación que se va a finalizar.
  final String asignacionId;

  const CierreEntregaPantalla({super.key, required this.asignacionId});

  @override
  State<CierreEntregaPantalla> createState() => _CierreEntregaPantallaState();
}

class _CierreEntregaPantallaState extends State<CierreEntregaPantalla> {
  // Resultado seleccionado inicialmente: entrega completada.
  ResultadoEntrega _resultado = ResultadoEntrega.entregada;

  // Guarda la hora real de entrega, inicialmente con la hora actual en UTC.
  DateTime _hora = ahoraUtc();

  // Controla el campo donde se describen los detalles del cierre.
  final _comentario = TextEditingController();

  // Indica si se está procesando el registro para evitar envíos repetidos.
  bool _enviando = false;

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  // Permite modificar la hora de entrega desde un selector de hora.
  Future<void> _elegirHora() async {
    // Convierte la hora almacenada a la hora local para mostrarla correctamente.
    final local = aHoraLocal(_hora);

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: local.hour, minute: local.minute),
    );

    if (t != null) {
      setState(
        // Guarda nuevamente el valor convertido a UTC.
        () => _hora = utcDesdeHoraLocal(
          local.year,
          local.month,
          local.day,
          t.hour,
          t.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);

    // Recupera la asignación que se desea cerrar.
    final a = e.asignacion(widget.asignacionId);

    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('Entrega no encontrada.'),
      );
    }

    // Comprueba si el resultado seleccionado requiere una observación.
    final requiereObs = resultadoRequiereObservacion(_resultado);

    return Scaffold(
      appBar: AppBar(title: Text('Cerrar entrega ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Seccion('Resultado'),

          // Permite seleccionar el resultado final de la entrega.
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

          // El mensaje cambia según si el resultado requiere observaciones.
          Text(
            requiereObs
                ? 'El pedido quedará como ENTREGA INCOMPLETA. Explica qué pasó.'
                : 'El pedido quedará como ENTREGADO.',
            style: const TextStyle(color: gris, fontSize: 12),
          ),

          const Seccion('Hora real de entrega'),

          // Muestra la hora registrada y permite modificarla.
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

          // Permite explicar cualquier situación relacionada con el resultado.
          TextField(
            controller: _comentario,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: requiereObs
                  ? 'Observaciones (obligatorias)'
                  : 'Observaciones (opcional)',

              // Informa cuántas observaciones se habían registrado previamente.
              helperText: e.observacionesDe(a.pedidoId).isNotEmpty
                  ? 'Ya registraste ${e.observacionesDe(a.pedidoId).length} observación(es).'
                  : null,
            ),
          ),

          const SizedBox(height: 18),

          // Envía el resultado final para actualizar el registro de la entrega.
          BotonPrincipal(
            texto: 'Finalizar entrega',
            icono: Icons.task_alt,
            cargando: _enviando,
            onPressed: () async {
              setState(() => _enviando = true);

              final ok = await ejecutar(
                context,

                // Se envían la asignación, el resultado, la hora y el comentario.
                // La lógica correspondiente realiza el cierre y guarda los datos.
                () => e.cerrarEntrega(
                  asignacion: a,
                  resultado: _resultado,
                  horaEntrega: _hora,
                  comentario: _comentario.text,
                ),
                exito: 'Entrega finalizada.',
              );

              // Comprueba que la pantalla siga activa antes de actualizarla.
              if (!context.mounted) return;

              setState(() => _enviando = false);

              // Si el registro terminó correctamente, regresa a la pantalla anterior.
              if (ok) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
