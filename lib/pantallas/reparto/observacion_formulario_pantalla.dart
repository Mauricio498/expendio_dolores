import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';

/// Tipo (CLIENTE_AUSENTE, DIRECCION_INCORRECTA, PRODUCTO_DAÑADO u OTRO),
/// descripción y foto opcional. La fecha la registra la app.
class ObservacionFormularioPantalla extends StatefulWidget {
  final String asignacionId;
  const ObservacionFormularioPantalla({super.key, required this.asignacionId});

  @override
  State<ObservacionFormularioPantalla> createState() =>
      _ObservacionFormularioPantallaState();
}

class _ObservacionFormularioPantallaState
    extends State<ObservacionFormularioPantalla> {
  TipoObservacion _tipo = TipoObservacion.clienteAusente;
  final _descripcion = TextEditingController();
  Uint8List? _foto;
  String? _nombreFoto;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    final img = await elegirImagen(context);
    if (img == null || !mounted) return;
    final error = validarArchivoEvidencia(img.nombre, img.bytes.length);
    if (error != null) {
      mostrarMensaje(context, error, error: true);
      return;
    }
    setState(() {
      _foto = img.bytes;
      _nombreFoto = img.nombre;
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final a = e.asignacion(widget.asignacionId);
    if (a == null) {
      return Scaffold(appBar: AppBar(), body: const MensajeVacio('Entrega no encontrada.'));
    }
    return Scaffold(
      appBar: AppBar(title: Text('Observación · ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Seccion('Tipo'),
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
          TextField(
            controller: _descripcion,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),
          const SizedBox(height: 12),
          if (_foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(_foto!, height: 180, fit: BoxFit.cover),
            ),
          TextButton.icon(
            onPressed: _tomarFoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(_foto == null ? 'Agregar fotografía (opcional)' : 'Cambiar foto'),
          ),
          const Text(
            'La fecha y hora se registran automáticamente.',
            style: TextStyle(color: gris, fontSize: 12),
          ),
          const SizedBox(height: 16),
          BotonPrincipal(
            texto: 'Guardar observación',
            icono: Icons.save_outlined,
            onPressed: () async {
              final ok = await ejecutar(
                context,
                () => e.registrarObservacion(
                  asignacion: a,
                  tipo: _tipo,
                  descripcion: _descripcion.text,
                  foto: _foto,
                  nombreFoto: _nombreFoto,
                ),
                exito: 'Observación registrada.',
              );
              if (ok && context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
