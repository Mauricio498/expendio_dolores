
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';

/// Pantalla para registrar una evidencia fotográfica de una entrega.
/// Permite agregar una imagen, una descripción y confirmar el consentimiento
/// cuando la fotografía muestra personas o el domicilio.
class EvidenciaPantalla extends StatefulWidget {
  // Identifica la asignación a la que pertenecerá la evidencia.
  final String asignacionId;

  const EvidenciaPantalla({super.key, required this.asignacionId});

  @override
  State<EvidenciaPantalla> createState() => _EvidenciaPantallaState();
}

class _EvidenciaPantallaState extends State<EvidenciaPantalla> {
  // Controla el texto escrito en la descripción de la evidencia.
  final _descripcion = TextEditingController();

  // Almacena temporalmente la imagen seleccionada en formato de bytes.
  Uint8List? _bytes;

  // Guarda el nombre original del archivo seleccionado.
  String? _nombre;

  // Contiene el mensaje de error cuando la imagen no cumple los requisitos.
  String? _error;

  // Indica si la fotografía muestra personas o el domicilio.
  bool _muestraPersonas = false;

  // Confirma que se cuenta con el consentimiento de la persona fotografiada.
  bool _consentimiento = false;

  @override
  void dispose() {
    // Libera el controlador cuando se cierra la pantalla.
    _descripcion.dispose();
    super.dispose();
  }

  // Permite seleccionar una imagen y comprobar si cumple las condiciones.
  Future<void> _capturar() async {
    final img = await elegirImagen(context);

    // Si el usuario cancela la selección, no se modifica el estado.
    if (img == null) return;

    setState(() {
      // Se guardan los datos de la imagen seleccionada.
      _bytes = img.bytes;
      _nombre = img.nombre;

      // Se comprueba el formato y el tamaño del archivo.
      _error = validarArchivoEvidencia(img.nombre, img.bytes.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);

    // Recupera la asignación correspondiente a esta evidencia.
    final a = e.asignacion(widget.asignacionId);

    // Si la entrega ya no existe, se muestra un mensaje y se detiene la pantalla.
    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('Entrega no encontrada.'),
      );
    }

    // Determina si la evidencia puede guardarse:
    // debe existir una imagen válida y, si aparecen personas o el domicilio,
    // también debe haberse confirmado el consentimiento.
    final puedeGuardar = _bytes != null &&
        _error == null &&
        (!_muestraPersonas || _consentimiento);

    return Scaffold(
      appBar: AppBar(title: Text('Evidencia · ${a.folio}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Área para seleccionar una imagen o visualizar la ya seleccionada.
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
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 48,
                          color: gris,
                        ),
                        SizedBox(height: 6),
                        Text('Toca para tomar la foto'),
                      ],
                    )
                  // Muestra una vista previa de la imagen utilizando sus bytes.
                  : Image.memory(_bytes!, fit: BoxFit.cover),
            ),
          ),

          const SizedBox(height: 6),

          // Informa si la imagen tiene algún error o muestra su nombre y tamaño.
          Text(
            _error ??
                (_bytes == null
                    ? 'Formatos: JPG o PNG · máximo ${tamanoMaximoEvidencia ~/ 1024} KB'
                    : '$_nombre · ${(_bytes!.length / 1024).round()} KB ✓'),
            style: TextStyle(
              color: _error == null ? gris : Colors.red,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          // Campo para agregar información adicional sobre la fotografía.
          TextField(
            controller: _descripcion,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),

          // El repartidor indica si aparecen personas o el domicilio.
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('La foto muestra personas o el domicilio'),
            value: _muestraPersonas,
            onChanged: (v) => setState(() => _muestraPersonas = v ?? false),
          ),

          // Esta confirmación solamente aparece cuando se marca la opción anterior.
          if (_muestraPersonas)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'La persona fotografiada dio su consentimiento',
              ),
              subtitle: const Text('Pídelo antes de tomar la foto.'),
              value: _consentimiento,
              onChanged: (v) => setState(() => _consentimiento = v ?? false),
            ),

          const SizedBox(height: 16),

          // Guarda la evidencia solamente cuando se cumplen las condiciones.
          BotonPrincipal(
            texto: 'Guardar evidencia',
            icono: Icons.cloud_upload_outlined,
            onPressed: !puedeGuardar
                ? null
                : () async {
                    final ok = await ejecutar(
                      context,

                      // Envía los datos de la evidencia al estado de la aplicación.
                      // Desde aquí se realiza el registro correspondiente en Firestore.
                      () => e.registrarEvidencia(
                        asignacion: a,
                        nombreArchivo: _nombre!,
                        bytes: _bytes!,
                        descripcion: _descripcion.text,
                        consentimiento: _consentimiento,
                      ),
                      exito: 'Evidencia guardada.',
                    );

                    // Si el registro fue exitoso, regresa al detalle de la entrega.
                    if (ok && context.mounted) Navigator.pop(context);
                  },
          ),
        ],
      ),
    );
  }
}
