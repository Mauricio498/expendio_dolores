import 'conversion.dart';

class Categoria {
  final String id;
  final String nombre;
  final String descripcion;
  final bool activa;

  const Categoria({
    required this.id,
    required this.nombre,
    this.descripcion = '',
    this.activa = true,
  });

  Categoria copyWith({String? nombre, String? descripcion, bool? activa}) =>
      Categoria(
        id: id,
        nombre: nombre ?? this.nombre,
        descripcion: descripcion ?? this.descripcion,
        activa: activa ?? this.activa,
      );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'activa': activa,
  };

  factory Categoria.fromMap(String id, Map<String, dynamic> m) => Categoria(
    id: id,
    nombre: textoDesde(m['nombre']),
    descripcion: textoDesde(m['descripcion']),
    activa: m['activa'] != false,
  );
}

/// Producto del catálogo. [activo] = false es la baja lógica (se conserva
/// para el historial de pedidos). [disponible] indica si hay existencia.
class Producto {
  final String id;
  final String categoriaId;
  final String nombre;
  final String descripcion;
  final String presentacion;
  final double precio;

  /// Imagen comprimida en base64 (opcional). Ver README: en el plan gratuito
  /// de Firebase no hay Cloud Storage, por eso la imagen va en el documento.
  final String? imagenBase64;
  final bool disponible;
  final bool activo;

  const Producto({
    required this.id,
    required this.categoriaId,
    required this.nombre,
    required this.precio,
    this.descripcion = '',
    this.presentacion = '',
    this.imagenBase64,
    this.disponible = true,
    this.activo = true,
  });

  /// Se puede vender solo si está activo y disponible.
  bool get vendible => activo && disponible;

  Producto copyWith({
    String? categoriaId,
    String? nombre,
    String? descripcion,
    String? presentacion,
    double? precio,
    String? imagenBase64,
    bool? disponible,
    bool? activo,
  }) => Producto(
    id: id,
    categoriaId: categoriaId ?? this.categoriaId,
    nombre: nombre ?? this.nombre,
    descripcion: descripcion ?? this.descripcion,
    presentacion: presentacion ?? this.presentacion,
    precio: precio ?? this.precio,
    imagenBase64: imagenBase64 ?? this.imagenBase64,
    disponible: disponible ?? this.disponible,
    activo: activo ?? this.activo,
  );

  Map<String, dynamic> toMap() => {
    'categoriaId': categoriaId,
    'nombre': nombre,
    'descripcion': descripcion,
    'presentacion': presentacion,
    'precio': precio,
    'imagenBase64': imagenBase64,
    'disponible': disponible,
    'activo': activo,
  };

  factory Producto.fromMap(String id, Map<String, dynamic> m) => Producto(
    id: id,
    categoriaId: textoDesde(m['categoriaId']),
    nombre: textoDesde(m['nombre']),
    descripcion: textoDesde(m['descripcion']),
    presentacion: textoDesde(m['presentacion']),
    precio: numeroDesde(m['precio']),
    imagenBase64: m['imagenBase64'] as String?,
    disponible: m['disponible'] != false,
    activo: m['activo'] != false,
  );
}
