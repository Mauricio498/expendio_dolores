import '../modelos/catalogo.dart';
import '../modelos/error_negocio.dart';
import '../modelos/pedido.dart';

// Operaciones del carrito. Son funciones puras: reciben el mapa
// productoId -> cantidad y regresan uno nuevo (fáciles de probar).

const int cantidadMaximaPorProducto = 50;

Map<String, int> agregarAlCarrito(
  Map<String, int> items,
  Producto producto, {
  int cantidad = 1,
}) {
  if (!producto.vendible) {
    throw const ErrorNegocio('Este producto no está disponible.');
  }
  final nueva = (items[producto.id] ?? 0) + cantidad;
  if (nueva > cantidadMaximaPorProducto) {
    throw const ErrorNegocio(
      'Máximo $cantidadMaximaPorProducto piezas por producto.',
    );
  }
  return {...items, producto.id: nueva};
}

/// Cambia la cantidad. Con 0 o menos el producto se quita del carrito.
Map<String, int> cambiarCantidad(
  Map<String, int> items,
  String productoId,
  int cantidad,
) {
  final copia = {...items};
  if (cantidad <= 0) {
    copia.remove(productoId);
  } else {
    copia[productoId] = cantidad > cantidadMaximaPorProducto
        ? cantidadMaximaPorProducto
        : cantidad;
  }
  return copia;
}

/// Quita productos que dejaron de estar disponibles o que ya no existen.
/// Regresa el carrito limpio y los nombres de lo que se quitó.
({Map<String, int> items, List<String> quitados}) quitarNoVendibles(
  Map<String, int> items,
  Map<String, Producto> productosPorId,
) {
  final limpio = <String, int>{};
  final quitados = <String>[];
  items.forEach((id, cantidad) {
    final p = productosPorId[id];
    if (p != null && p.vendible) {
      limpio[id] = cantidad;
    } else {
      quitados.add(p?.nombre ?? 'Producto eliminado');
    }
  });
  return (items: limpio, quitados: quitados);
}

/// Convierte el carrito en detalles del pedido con el precio VIGENTE.
/// Lanza [ErrorNegocio] si algo no está disponible o el carrito está vacío.
List<DetallePedido> detallesDesdeCarrito(
  Map<String, int> items,
  Map<String, Producto> productosPorId,
) {
  if (items.isEmpty) throw const ErrorNegocio('El carrito está vacío.');
  final detalles = <DetallePedido>[];
  items.forEach((id, cantidad) {
    final p = productosPorId[id];
    if (p == null || !p.vendible) {
      throw ErrorNegocio(
        '${p?.nombre ?? 'Un producto'} ya no está disponible. '
        'Revisa tu carrito.',
      );
    }
    detalles.add(
      DetallePedido(
        productoId: p.id,
        nombre: p.nombre,
        precioUnitario: p.precio,
        cantidad: cantidad,
      ),
    );
  });
  return detalles;
}
