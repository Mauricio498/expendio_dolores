import 'package:expendio_dolores/logica/permisos.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:expendio_dolores/modelos/usuario.dart';
import 'package:flutter_test/flutter_test.dart';

Usuario _u(String id, Rol rol, [EstadoCuenta e = EstadoCuenta.activo]) =>
    Usuario(
      id: id,
      nombre: id,
      telefono: '',
      correo: '$id@x.mx',
      rol: rol,
      estado: e,
      fechaRegistro: DateTime.utc(2026),
    );

void main() {
  final pedido = Pedido(
    id: 'p',
    folio: 'p',
    clienteId: 'cli',
    clienteNombre: 'Cli',
    clienteTelefono: '4181234567',
    fecha: DateTime.utc(2026),
    tipoEntrega: TipoEntrega.domicilio,
    detalles: const [],
    costoEnvio: 0,
    estado: EstadoPedido.listo,
    historial: const [],
    repartidorId: 'rep',
  );

  test('solo cuentas activas operan', () {
    expect(puedeOperar(_u('a', Rol.cliente)), isTrue);
    expect(puedeOperar(_u('a', Rol.cliente, EstadoCuenta.suspendido)), isFalse);
    expect(puedeOperar(_u('a', Rol.cliente, EstadoCuenta.inactivo)), isFalse);
  });

  test('permisos por rol', () {
    expect(puedeGestionarCatalogo(Rol.personal), isTrue);
    expect(puedeGestionarCatalogo(Rol.cliente), isFalse);
    expect(puedeAsignarReparto(Rol.repartidor), isFalse);
    expect(puedeAdministrarUsuarios(Rol.administrador), isTrue);
    expect(puedeAdministrarUsuarios(Rol.personal), isFalse);
    expect(puedeComprar(Rol.cliente), isTrue);
  });

  test('acceso a pedidos', () {
    expect(puedeVerPedido(_u('cli', Rol.cliente), pedido), isTrue);
    expect(puedeVerPedido(_u('otro', Rol.cliente), pedido), isFalse);
    expect(puedeVerPedido(_u('rep', Rol.repartidor), pedido), isTrue);
    expect(puedeVerPedido(_u('rep2', Rol.repartidor), pedido), isFalse);
    expect(puedeVerDatosDeContacto(_u('per', Rol.personal), pedido), isTrue);
  });
}
