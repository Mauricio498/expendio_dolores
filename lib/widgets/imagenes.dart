import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'tema.dart';

/// Imagen guardada en base64; si no hay, muestra un ícono.
class ImagenBase64 extends StatelessWidget {
  final String? base64;
  final double? alto;
  final IconData iconoVacio;
  final double radio;
  const ImagenBase64(
    this.base64, {
    super.key,
    this.alto,
    this.iconoVacio = Icons.bakery_dining,
    this.radio = 0,
  });

  @override
  Widget build(BuildContext context) {
    Widget hijo;
    final b = base64;
    Uint8List? bytes;
    if (b != null && b.isNotEmpty) {
      try {
        bytes = base64Decode(b);
      } catch (_) {
        bytes = null;
      }
    }
    if (bytes != null) {
      hijo = Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: alto,
        gaplessPlayback: true,
      );
    } else {
      hijo = Container(
        color: pan,
        height: alto,
        width: double.infinity,
        alignment: Alignment.center,
        child: Icon(iconoVacio, size: 48, color: panOscuro),
      );
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radio), child: hijo);
  }
}

typedef ImagenElegida = ({Uint8List bytes, String nombre});

/// Pregunta cámara o galería y regresa la imagen comprimida.
/// [anchoMaximo] y [calidad] mantienen el archivo pequeño (Firestore admite
/// documentos de hasta 1 MiB).
Future<ImagenElegida?> elegirImagen(
  BuildContext context, {
  double anchoMaximo = 1024,
  int calidad = 60,
}) async {
  final origen = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Tomar foto'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Elegir de la galería'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (origen == null) return null;
  final archivo = await ImagePicker().pickImage(
    source: origen,
    maxWidth: anchoMaximo,
    maxHeight: anchoMaximo,
    imageQuality: calidad,
  );
  if (archivo == null) return null;
  return (bytes: await archivo.readAsBytes(), nombre: archivo.name);
}
