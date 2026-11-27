import 'package:expendio_dolores/logica/carrito_logica.dart';
import 'package:expendio_dolores/modelos/catalogo.dart';
import 'package:expendio_dolores/modelos/error_negocio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pan = Producto(id: 'p1', categoriaId: 'c1', nombre: 'Pan', precio: 36);
  const donas = Producto(
    id: 'p2',
    categoriaId: 'c1',
    nombre: 'Donas',
    precio: 10,
    disponible: false,
  );
  const baja = Producto(
    id: 'p3',
    categoriaId: 'c1',
    nombre: 'Baja',
    precio: 5,
    activo: false,
  );

  test('agregar suma cantidades', () {
    var c = agregarAlCarrito({}, pan);
    c = agregarAlCarrito(c, pan, cantidad: 2);
    expect(c, {'p1': 3});
  });

  test('no se agregan productos no disponibles o dados de baja', () {
    expect(() => agregarAlCarrito({}, donas), throwsA(isA<ErrorNegocio>()));
    expect(() => agregarAlCarrito({}, baja), throwsA(isA<ErrorNegocio>()));
  });

  test('cantidad 0 quita el producto', () {
    expect(cambiarCantidad({'p1': 2}, 'p1', 0), isEmpty);
    expect(cambiarCantidad({'p1': 2}, 'p1', 5), {'p1': 5});
  });

  test('quitarNoVendibles limpia el carrito', () {
    final r = quitarNoVendibles(
      {'p1': 1, 'p2': 2, 'zz': 1},
      {'p1': pan, 'p2': donas},
    );
    expect(r.items, {'p1': 1});
    expect(r.quitados, ['Donas', 'Producto eliminado']);
  });

  test('detalles con el precio vigente', () {
    final d = detallesDesdeCarrito({'p1': 2}, {'p1': pan.copyWith(precio: 40)});
    expect(d.single.precioUnitario, 40);
    expect(d.single.importe, 80);
  });

  test('no se confirma con productos no disponibles o carrito vacío', () {
    expect(
      () => detallesDesdeCarrito({'p2': 1}, {'p2': donas}),
      throwsA(isA<ErrorNegocio>()),
    );
    expect(() => detallesDesdeCarrito({}, {}), throwsA(isA<ErrorNegocio>()));
  });
}
