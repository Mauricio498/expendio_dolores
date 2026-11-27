import '../modelos/enums.dart';
import '../modelos/pedido.dart';
import '../modelos/usuario.dart';

// Qué puede hacer cada rol. Las pantallas lo usan para mostrar u ocultar
// acciones; las reglas de Firestore (firestore.rules) aplican lo mismo en
// el servidor para que no se pueda saltar desde otra app.

bool puedeOperar(Usuario u) => u.estado == EstadoCuenta.activo;

bool puedeGestionarCatalogo(Rol rol) =>
    rol == Rol.personal || rol == Rol.administrador;

bool puedeAsignarReparto(Rol rol) =>
    rol == Rol.personal || rol == Rol.administrador;

bool puedeAdministrarUsuarios(Rol rol) => rol == Rol.administrador;

bool puedeComprar(Rol rol) => rol == Rol.cliente;

/// El cliente solo ve sus pedidos; el repartidor solo los asignados.
bool puedeVerPedido(Usuario u, Pedido p) => switch (u.rol) {
  Rol.cliente => p.clienteId == u.id,
  Rol.repartidor => p.repartidorId == u.id,
  Rol.personal || Rol.administrador => true,
};

/// Teléfono y dirección del cliente: solo el propio cliente, el personal,
/// el administrador y el repartidor asignado.
bool puedeVerDatosDeContacto(Usuario u, Pedido p) => puedeVerPedido(u, p);
