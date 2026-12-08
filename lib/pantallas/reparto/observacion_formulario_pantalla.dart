
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';

/// Formulario para registrar una incidencia durante una entrega.
/// Permite seleccionar un tipo de observación, agregar una descripción
/// y adjuntar una fotografía como respaldo, si es necesario.
class ObservacionFormularioPantalla extends StatefulWidget {
  // Identifica la asignación relacionada con la observación.
  final String asignacionId;

  const ObservacionFormularioPantalla({super.key, required this.asignacionId});

  @override
  State<ObservacionFormularioPantalla> createState() =>
      _ObservacionFormularioPantallaState();
}

class _ObservacionFormularioPantallaState
    extends State<ObservacionFormularioPantalla> {
  // Categoría seleccionada inicialmente para la incidencia.
  TipoObservacion _tipo = TipoObservacion.clienteAusente;

  // Controla el texto de la descripción.
  final _descripcion = TextEditingController();

  // Almacena temporalmente la fotografía seleccionada.
  Uint8List? _foto;

  // Guarda el nombre del archivo adjunto.
  String? _nombreFoto;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  // Permite seleccionar una fotografía y validar sus características.
  Future<void> _tomarFoto() async {
    final img = await elegirImagen(context);

    // Si no se seleccionó una imagen o la pantalla ya no está activa, se cancela.
    if (img == null || !mounted) return;

    // Se reutiliza la validación de archivos utilizada en las evidencias.
    final error = validarArchivoEvidencia(img.nombre, img.bytes.length);

    // Si la imagen no cumple los requisitos, se informa al usuario.
    if (error != null) {
      mostrarMensaje(context, error, error: true);
      return;
    }

    setState(() {
      // Guarda los datos de la fotografía seleccionada.
      _foto = img.bytes;
      _nombreFoto = img.nombre;
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);

    // Recupera la asignación a la que se asociará la observación.
    final a = e.asignacion(widget.asignacionId);

    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('Entrega no encontrada.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Observación · ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Seccion('Tipo'),

          // Presenta las categorías disponibles para clasificar la incidencia.
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final t in TipoObservacion.values)
                ChoiceChip(
                  label: Text(t.etiqueta),
                  selected: _tipo == t,
                  onSelected: (_) => setState(() => _tipo = t),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Campo para explicar qué ocurrió durante la entrega.
          TextField(
            controller: _descripcion,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),

          const SizedBox(height: 12),

          // Si existe una fotografía, se muestra una vista previa.
          if (_foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(_foto!, height: 180, fit: BoxFit.cover),
            ),

          // La fotografía es opcional y puede cambiarse antes de guardar.
          TextButton.icon(
            onPressed: _tomarFoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(
              _foto == null ? 'Agregar fotografía (opcional)' : 'Cambiar foto',
            ),
          ),

          const Text(
            'La fecha y hora se registran automáticamente.',
            style: TextStyle(color: gris, fontSize: 12),
          ),

          const SizedBox(height: 16),

          // Registra la observación con la información proporcionada.
          BotonPrincipal(
            texto: 'Guardar observación',
            icono: Icons.save_outlined,
            onPressed: () async {
              final ok = await ejecutar(
                context,

                // Envía los datos al método encargado de registrar la observación.
                // La fecha y hora se gestionan durante ese proceso.
                () => e.registrarObservacion(
                  asignacion: a,
                  tipo: _tipo,
                  descripcion: _descripcion.text,
                  foto: _foto,
                  nombreFoto: _nombreFoto,
                ),
                exito: 'Observación registrada.',
              );

              // Si se guardó correctamente, vuelve al detalle de la entrega.
              if (ok && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
