import '../logica/calculos_pedido.dart';
import '../modelos/catalogo.dart';
import '../modelos/direccion.dart';
import '../modelos/enums.dart';
import '../modelos/notificacion.dart';
import '../modelos/pedido.dart';
import '../modelos/reparto.dart';
import '../modelos/usuario.dart';
import 'base_datos.dart';
import 'memoria/autenticacion_memoria.dart';

// Datos de ejemplo. El catálogo también se puede cargar en Firestore desde
// el menú del administrador ("Cargar catálogo de ejemplo").

const contrasenaDemo = 'Demo1234';

const categoriasEjemplo = [
  Categoria(id: 'c1', nombre: 'Pan de caja', descripcion: 'Pan para sándwiches y uso diario'),
  Categoria(id: 'c2', nombre: 'Bollería', descripcion: 'Roles y piezas de bollería'),
  Categoria(id: 'c3', nombre: 'Pastelitos', descripcion: 'Pan dulce empaquetado'),
  Categoria(id: 'c4', nombre: 'Tostadas', descripcion: 'Pan tostado'),
  Categoria(id: 'c5', nombre: 'Pan dulce', descripcion: 'Panqués y variedades dulces'),
];

const productosEjemplo = [
  Producto(id: 'p1', categoriaId: 'c1', nombre: 'Pan Blanco Grande 620 g', presentacion: 'Bolsa 620 g', descripcion: 'Pan blanco para sándwiches.', precio: 36),
  Producto(id: 'p2', categoriaId: 'c1', nombre: 'Pan Integral Grande', presentacion: 'Bolsa', descripcion: 'Pan integral para el consumo diario.', precio: 39),
  Producto(id: 'p3', categoriaId: 'c4', nombre: 'Pan Tostado Clásico', presentacion: 'Paquete', descripcion: 'Pan tostado clásico.', precio: 30),
  Producto(id: 'p4', categoriaId: 'c3', nombre: 'Mantecadas sabor vainilla', presentacion: 'Paquete', descripcion: 'Mantecadas sabor vainilla.', precio: 20),
  Producto(id: 'p5', categoriaId: 'c2', nombre: 'Roles de canela', presentacion: 'Paquete 2 piezas', descripcion: 'Roles con canela.', precio: 13),
  Producto(id: 'p6', categoriaId: 'c3', nombre: 'Donas', presentacion: 'Paquete', descripcion: 'Donas empaquetadas.', precio: 10, disponible: false),
  Producto(id: 'p7', categoriaId: 'c3', nombre: 'Panquecitos con chispas', presentacion: 'Paquete', descripcion: 'Panquecitos con chispas de chocolate.', precio: 15),
  Producto(id: 'p8', categoriaId: 'c5', nombre: 'Rebanadas', presentacion: 'Paquete', descripcion: 'Rebanadas dulces empaquetadas.', precio: 5),
  Producto(id: 'p9', categoriaId: 'c5', nombre: 'Panqué con nuez', presentacion: 'Paquete', descripcion: 'Panqué con nuez.', precio: 39),
  Producto(id: 'p10', categoriaId: 'c1', nombre: 'Medias Noches', presentacion: 'Paquete', descripcion: 'Pan para preparar hot dogs.', precio: 48),
  Producto(id: 'p11', categoriaId: 'c5', nombre: 'Conchas sabor vainilla', presentacion: 'Paquete', descripcion: 'Pan dulce sabor vainilla.', precio: 18),
  Producto(id: 'p12', categoriaId: 'c5', nombre: 'Colchones sabor naranja', presentacion: 'Paquete', descripcion: 'Pan dulce sabor naranja.', precio: 16),
];

/// Sube categorías y productos de ejemplo (sirve también para Firestore).
Future<void> cargarCatalogoEjemplo(BaseDatos db) async {
  for (final c in categoriasEjemplo) {
    await db.guardar(Colecciones.categorias, c.id, c.toMap());
  }
  for (final p in productosEjemplo) {
    await db.guardar(Colecciones.productos, p.id, p.toMap());
  }
}

/// Llena la base en memoria con usuarios, catálogo y pedidos de ejemplo.
Future<void> cargarDatosDemo(BaseDatos db, AutenticacionMemoria auth) async {
  final hoy = DateTime.now().toUtc();
  final usuarios = [
    ('u-cliente', 'Mauricio Pérez', 'cliente@expendiodolores.mx', '4181234567', Rol.cliente, EstadoCuenta.activo),
    ('u-personal', 'Luis Manuel Arteaga Cruz', 'personal@expendiodolores.mx', '4181230000', Rol.personal, EstadoCuenta.activo),
    ('u-repartidor', 'Alfonso Alderete', 'repartidor@expendiodolores.mx', '4181231111', Rol.repartidor, EstadoCuenta.activo),
    ('u-repartidor2', 'Daniela Ramírez', 'repartidor2@expendiodolores.mx', '4181233333', Rol.repartidor, EstadoCuenta.activo),
    ('u-admin', 'Mau Pérez', 'admin@expendiodolores.mx', '4181232222', Rol.administrador, EstadoCuenta.activo),
    ('u-suspendido', 'Cuenta Suspendida', 'suspendido@expendiodolores.mx', '4181234444', Rol.cliente, EstadoCuenta.suspendido),
  ];
  for (final (id, nombre, correo, tel, rol, estado) in usuarios) {
    auth.crearCuenta(correo, contrasenaDemo, uid: id);
    await db.guardar(
      Colecciones.usuarios,
      id,
      Usuario(
        id: id,
        nombre: nombre,
        telefono: tel,
        correo: correo,
        rol: rol,
        estado: estado,
        fechaRegistro: hoy.subtract(const Duration(days: 30)),
      ).toMap(),
    );
  }

  await cargarCatalogoEjemplo(db);

  const casa = Direccion(
    id: 'd1',
    usuarioId: 'u-cliente',
    alias: 'Casa',
    calle: 'Calle Hidalgo',
    numero: '12',
    colonia: 'Zona Centro',
    ciudad: 'Dolores Hidalgo',
    codigoPostal: '37800',
    latitud: 21.1561,
    longitud: -100.9318,
    principal: true,
  );
  await db.guardar(Colecciones.direcciones, casa.id, casa.toMap());

  Pedido pedido(
    String id,
    int n,
    Duration hace,
    TipoEntrega tipo,
    EstadoPedido estado,
    List<DetallePedido> detalles, {
    String? repartidorId,
  }) {
    final fecha = hoy.subtract(hace);
    final subtotal = calcularSubtotal(detalles);
    return Pedido(
      id: id,
      folio: formatearFolio(n),
      clienteId: 'u-cliente',
      clienteNombre: 'Mauricio Pérez',
      clienteTelefono: '4181234567',
      fecha: fecha,
      tipoEntrega: tipo,
      direccionId: tipo == TipoEntrega.domicilio ? casa.id : null,
      direccionCopia: tipo == TipoEntrega.domicilio ? casa.textoCompleto : null,
      latitud: tipo == TipoEntrega.domicilio ? casa.latitud : null,
      longitud: tipo == TipoEntrega.domicilio ? casa.longitud : null,
      detalles: detalles,
      costoEnvio: calcularCostoEnvio(tipo, subtotal),
      estado: estado,
      repartidorId: repartidorId,
      historial: [
        HistorialEstado(
          estadoAnterior: null,
          estadoNuevo: EstadoPedido.pendiente,
          fecha: fecha,
          usuarioId: 'u-cliente',
          comentario: 'Pedido registrado',
        ),
        if (estado != EstadoPedido.pendiente)
          HistorialEstado(
            estadoAnterior: EstadoPedido.pendiente,
            estadoNuevo: estado,
            fecha: fecha.add(const Duration(minutes: 30)),
            usuarioId: 'u-personal',
            comentario: 'Actualizado por el personal',
          ),
      ],
    );
  }

  final pedidos = [
    pedido('ped-1', 1, const Duration(days: 1), TipoEntrega.recogidaEstablecimiento, EstadoPedido.entregado, const [
      DetallePedido(productoId: 'p5', nombre: 'Roles de canela', precioUnitario: 13, cantidad: 3),
    ]),
    pedido('ped-2', 2, const Duration(hours: 3), TipoEntrega.domicilio, EstadoPedido.listo, const [
      DetallePedido(productoId: 'p1', nombre: 'Pan Blanco Grande 620 g', precioUnitario: 36, cantidad: 2),
      DetallePedido(productoId: 'p4', nombre: 'Mantecadas sabor vainilla', precioUnitario: 20, cantidad: 2),
    ], repartidorId: 'u-repartidor'),
    pedido('ped-3', 3, const Duration(minutes: 20), TipoEntrega.domicilio, EstadoPedido.pendiente, const [
      DetallePedido(productoId: 'p9', nombre: 'Panqué con nuez', precioUnitario: 39, cantidad: 1),
    ]),
  ];
  for (final p in pedidos) {
    await db.guardar(Colecciones.pedidos, p.id, p.toMap());
  }
  // Deja el contador en 3 para que el siguiente folio sea PED-00004.
  for (var i = 0; i < pedidos.length; i++) {
    await db.siguienteConsecutivo(Colecciones.pedidos);
  }

  final asignacion = AsignacionReparto(
    id: 'asig-1',
    pedidoId: 'ped-2',
    folio: formatearFolio(2),
    repartidorId: 'u-repartidor',
    repartidorNombre: 'Alfonso Alderete',
    fechaAsignacion: hoy.subtract(const Duration(hours: 2)),
    fechaEntrega: hoy,
    estado: EstadoAsignacion.asignada,
    observaciones: 'Tocar el timbre dos veces',
  );
  await db.guardar(Colecciones.asignaciones, asignacion.id, asignacion.toMap());

  final aviso = Notificacion(
    id: 'n1',
    usuarioId: 'u-cliente',
    tipo: TipoNotificacion.pedido,
    mensaje: 'Tu pedido ${formatearFolio(2)} está listo y pronto saldrá a reparto.',
    pedidoId: 'ped-2',
    fecha: hoy.subtract(const Duration(hours: 1)),
  );
  await db.guardar(Colecciones.notificaciones, aviso.id, aviso.toMap());
}
