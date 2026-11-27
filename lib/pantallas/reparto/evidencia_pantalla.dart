import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';

/// Captura de evidencia: valida formato (JPG/PNG) y tamaño, registra fecha
/// y descripción, y pide consentimiento si aparecen personas o domicilios.
class EvidenciaPantalla extends StatefulWidget {
  final String asignacionId;
  const EvidenciaPantalla({super.key, required this.asignacionId});

  @override
  State<EvidenciaPantalla> createState() => _EvidenciaPantallaState();
}

class _EvidenciaPantallaState extends State<EvidenciaPantalla> {
  final _descripcion = TextEditingController();
  Uint8List? _bytes;
  String? _nombre;
  String? _error;
  bool _muestraPersonas = false;
  bool _consentimiento = false;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _capturar() async {
    final img = await elegirImagen(context);
    if (img == null) return;
    setState(() {
      _bytes = img.bytes;
      _nombre = img.nombre;
      _error = validarArchivoEvidencia(img.nombre, img.bytes.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final a = e.asignacion(widget.asignacionId);
    if (a == null) {
      return Scaffold(appBar: AppBar(), body: const MensajeVacio('Entrega no encontrada.'));
    }
    final puedeGuardar = _bytes != null &&
        _error == null &&
        (!_muestraPersonas || _consentimiento);

    return Scaffold(
      appBar: AppBar(title: Text('Evidencia · ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          GestureDetector(
            onTap: _capturar,
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: borde),
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: _bytes == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 48, color: gris),
                        SizedBox(height: 6),
                        Text('Toca para tomar la foto'),
                      ],
                    )
                  : Image.memory(_bytes!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _error ??
                (_bytes == null
                    ? 'Formatos: JPG o PNG · máximo ${tamanoMaximoEvidencia ~/ 1024} KB'
                    : '$_nombre · ${(_bytes!.length / 1024).round()} KB ✓'),
            style: TextStyle(color: _error == null ? gris : Colors.red, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descripcion,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('La foto muestra personas o el domicilio'),
            value: _muestraPersonas,
            onChanged: (v) => setState(() => _muestraPersonas = v ?? false),
          ),
          if (_muestraPersonas)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('La persona fotografiada dio su consentimiento'),
              subtitle: const Text('Pídelo antes de tomar la foto.'),
              value: _consentimiento,
              onChanged: (v) => setState(() => _consentimiento = v ?? false),
            ),
          const SizedBox(height: 16),
          BotonPrincipal(
            texto: 'Guardar evidencia',
            icono: Icons.cloud_upload_outlined,
            onPressed: !puedeGuardar
                ? null
                : () async {
                    final ok = await ejecutar(
                      context,
                      () => e.registrarEvidencia(
                        asignacion: a,
                        nombreArchivo: _nombre!,
                        bytes: _bytes!,
                        descripcion: _descripcion.text,
                        consentimiento: _consentimiento,
                      ),
                      exito: 'Evidencia guardada.',
                    );
                    if (ok && context.mounted) Navigator.pop(context);
                  },
          ),
        ],
      ),
    );
  }
}
