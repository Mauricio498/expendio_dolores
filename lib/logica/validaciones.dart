// Validaciones de formularios. Regresan null si el valor es correcto o el
// mensaje de error (se pueden usar directo como `validator:` de un
// TextFormField).

String? validarRequerido(String? valor, [String campo = 'Este campo']) =>
    (valor == null || valor.trim().isEmpty) ? '$campo es obligatorio' : null;

String? validarCorreo(String? valor) {
  final v = valor?.trim() ?? '';
  if (v.isEmpty) return 'El correo es obligatorio';
  final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v);
  return ok ? null : 'Correo no válido';
}

/// Teléfono de México: 10 dígitos (se ignoran espacios y guiones).
String? validarTelefono(String? valor) {
  final digitos = (valor ?? '').replaceAll(RegExp(r'[\s-]'), '');
  if (digitos.isEmpty) return 'El teléfono es obligatorio';
  return RegExp(r'^\d{10}$').hasMatch(digitos)
      ? null
      : 'El teléfono debe tener 10 dígitos';
}

/// Mínimo 8 caracteres, con al menos una letra y un número.
String? validarContrasena(String? valor) {
  final v = valor ?? '';
  if (v.length < 8) return 'Mínimo 8 caracteres';
  if (!RegExp(r'[A-Za-zÁÉÍÓÚáéíóúÑñ]').hasMatch(v)) {
    return 'Incluye al menos una letra';
  }
  if (!RegExp(r'\d').hasMatch(v)) return 'Incluye al menos un número';
  return null;
}

String? validarPrecio(String? valor) {
  final n = double.tryParse((valor ?? '').trim());
  if (n == null) return 'Precio no válido';
  if (n <= 0) return 'El precio debe ser mayor a 0';
  if (n > 100000) return 'Precio demasiado alto';
  return null;
}

String? validarCodigoPostal(String? valor) =>
    RegExp(r'^\d{5}$').hasMatch(valor?.trim() ?? '')
    ? null
    : 'El código postal tiene 5 dígitos';

// ---- Evidencias ----

const formatosImagenPermitidos = {'jpg', 'jpeg', 'png'};

/// Límite por archivo. Firestore admite documentos de hasta 1 MiB y el
/// base64 crece ~33 %, por eso el archivo original no debe pasar de 700 KB.
const int tamanoMaximoEvidencia = 700 * 1024;

String extensionDe(String nombreArchivo) {
  final i = nombreArchivo.lastIndexOf('.');
  return i < 0 ? '' : nombreArchivo.substring(i + 1).toLowerCase();
}

String? validarArchivoEvidencia(String nombreArchivo, int tamanoBytes) {
  if (!formatosImagenPermitidos.contains(extensionDe(nombreArchivo))) {
    return 'Formato no permitido. Usa JPG o PNG.';
  }
  if (tamanoBytes <= 0) return 'El archivo está vacío.';
  if (tamanoBytes > tamanoMaximoEvidencia) {
    return 'La imagen pesa ${(tamanoBytes / 1024).round()} KB; '
        'el máximo es ${tamanoMaximoEvidencia ~/ 1024} KB.';
  }
  return null;
}
