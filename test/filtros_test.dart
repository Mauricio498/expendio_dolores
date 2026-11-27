import 'package:expendio_dolores/logica/filtros.dart';
import 'package:expendio_dolores/modelos/catalogo.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:expendio_dolores/modelos/usuario.dart';
import 'package:flutter_test/flutter_test.dart';

Pedido _pedido(String id, EstadoPedido estado, DateTime fecha) => Pedido(
  id: id,
  folio: id,
  clienteId: 'c',
  clienteNombre: 'C',
  clienteTelefono: '',
  fecha: fecha,
  tipoEntrega: TipoEntrega.domicilio,
  detalles: const [],
  costoEnvio: 0,
  estado: estado,
  historial: const [],
);

void main() {
  const productos = [
    Producto(id: '1', categoriaId: 'pan', nombre: 'Pan Blanco', precio: 36),
    Producto(id: '2', categoriaId: 'dulce', nombre: 'Panqué', precio: 39),
    Producto(
      id: '3',
      categoriaId: 'dulce',
      nombre: 'Donas',
      precio: 10,
      disponible: false,
    ),
    Producto(
      id: '4',
      categoriaId: 'pan',
      nombre: 'Pan viejo',
      precio: 1,
      activo: false,
    ),
  ];

  test('buscar sin acentos y ocultar bajas', () {
    expect(filtrarProductos(productos, texto: 'panque').map((p) => p.id), ['2']);
    expect(filtrarProductos(productos, texto: 'pan').map((p) => p.id), ['1', '2']);
    expect(
      filtrarProductos(productos, texto: 'pan', incluirInactivos: true).length,
      3,
    );
  });

  test('filtrar por categoría y disponibilidad', () {
    expect(filtrarProductos(productos, categoriaId: 'dulce').length, 2);
    expect(
      filtrarProductos(productos, categoriaId: 'dulce', soloDisponibles: true)
          .map((p) => p.id),
      ['2'],
    );
  });

  test('filtrar pedidos por estado y día, más recientes primero', () {
    final pedidos = [
      _pedido('a', EstadoPedido.pendiente, DateTime.utc(2026, 11, 24, 15)),
      _pedido('b', EstadoPedido.pendiente, DateTime.utc(2026, 11, 24, 18)),
      _pedido('c', EstadoPedido.entregado, DateTime.utc(2026, 11, 23, 15)),
    ];
    expect(filtrarPedidos(pedidos).map((p) => p.id), ['b', 'a', 'c']);
    expect(
      filtrarPedidos(pedidos, estado: EstadoPedido.entregado).map((p) => p.id),
      ['c'],
    );
    expect(
      filtrarPedidos(pedidos, dia: DateTime.utc(2026, 11, 24, 12)).length,
      2,
    );
  });

  test('filtrar usuarios por texto y rol', () {
    final usuarios = [
      Usuario(
        id: '1',
        nombre: 'Ana López',
        telefono: '4181112222',
        correo: 'ana@x.mx',
        rol: Rol.cliente,
        estado: EstadoCuenta.activo,
        fechaRegistro: DateTime.utc(2026),
      ),
      Usuario(
        id: '2',
        nombre: 'Beto',
        telefono: '4183334444',
        correo: 'beto@x.mx',
        rol: Rol.repartidor,
        estado: EstadoCuenta.activo,
        fechaRegistro: DateTime.utc(2026),
      ),
    ];
    expect(filtrarUsuarios(usuarios, texto: 'lopez').single.id, '1');
    expect(filtrarUsuarios(usuarios, rol: Rol.repartidor).single.id, '2');
    expect(filtrarUsuarios(usuarios, texto: '3334').single.id, '2');
  });
}
