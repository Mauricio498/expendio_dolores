import 'package:flutter/material.dart';

import '../../logica/permisos.dart';
import '../../modelos/enums.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../acceso/aviso_cuenta_pantalla.dart';
import '../acceso/inicio_sesion_pantalla.dart';
import '../carrito/carrito_pantalla.dart';
import '../catalogo/catalogo_gestion_pantalla.dart';
import '../catalogo/productos_pantalla.dart';
import '../dashboards/dashboard_admin.dart';
import '../dashboards/dashboard_cliente.dart';
import '../dashboards/dashboard_personal.dart';
import '../dashboards/dashboard_repartidor.dart';
import '../notificaciones/notificaciones_pantalla.dart';
import '../pedidos/pedidos_pantalla.dart';
import '../reparto/entregas_pantalla.dart';
import '../reparto/incidencias_pantalla.dart';
import '../reparto/reparto_pantalla.dart';
import '../usuarios/perfil_pantalla.dart';
import '../usuarios/usuarios_pantalla.dart';
import 'menu_cliente_pantalla.dart';

/// Cierra sesión y regresa al inicio de sesión desde cualquier pantalla.
Future<void> salirDeLaCuenta(BuildContext context) async {
  final navegador = Navigator.of(context);
  await EstadoScope.leer(context).cerrarSesion();
  navegador.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const InicioSesionPantalla()),
    (_) => false,
  );
}

class _Pestana {
  final String etiqueta;
  final IconData icono;
  final Widget pantalla;
  const _Pestana(this.etiqueta, this.icono, this.pantalla);
}

/// Navegación mínima por rol (barra inferior).
class PrincipalPantalla extends StatefulWidget {
  const PrincipalPantalla({super.key});

  /// Cambia de pestaña desde un dashboard (p. ej. "Ver catálogo").
  static void irAPestana(BuildContext context, int indice) => context
      .findAncestorStateOfType<_PrincipalPantallaState>()
      ?.cambiar(indice);

  @override
  State<PrincipalPantalla> createState() => _PrincipalPantallaState();
}

class _PrincipalPantallaState extends State<PrincipalPantalla> {
  int _indice = 0;

  void cambiar(int i) => setState(() => _indice = i);

  List<_Pestana> _pestanas(Rol rol) => switch (rol) {
    Rol.cliente => const [
      _Pestana('Inicio', Icons.home_outlined, DashboardCliente()),
      _Pestana('Catálogo', Icons.storefront_outlined, ProductosPantalla()),
      _Pestana('Carrito', Icons.shopping_cart_outlined, CarritoPantalla()),
      _Pestana('Mis pedidos', Icons.receipt_long_outlined, PedidosPantalla()),
      _Pestana('Más', Icons.menu, MenuClientePantalla()),
    ],
    Rol.personal => const [
      _Pestana('Dashboard', Icons.dashboard_outlined, DashboardPersonal()),
      _Pestana('Pedidos', Icons.receipt_long_outlined, PedidosPantalla()),
      _Pestana('Catálogo', Icons.inventory_2_outlined, CatalogoGestionPantalla()),
      _Pestana('Reparto', Icons.local_shipping_outlined, RepartoPantalla()),
    ],
    Rol.repartidor => const [
      _Pestana('Dashboard', Icons.dashboard_outlined, DashboardRepartidor()),
      _Pestana('Mis entregas', Icons.local_shipping_outlined, EntregasPantalla()),
      _Pestana('Perfil', Icons.person_outline, PerfilPantalla(enPestana: true)),
    ],
    Rol.administrador => const [
      _Pestana('Dashboard', Icons.dashboard_outlined, DashboardAdmin()),
      _Pestana('Usuarios', Icons.people_outline, UsuariosPantalla()),
      _Pestana('Catálogo', Icons.inventory_2_outlined, CatalogoGestionPantalla()),
      _Pestana('Pedidos', Icons.receipt_long_outlined, PedidosPantalla()),
      _Pestana('Incidencias', Icons.report_outlined, IncidenciasPantalla()),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final estado = EstadoScope.de(context);
    final u = estado.usuario;
    if (u == null) return const InicioSesionPantalla();
    if (!puedeOperar(u)) return AvisoCuentaPantalla(usuario: u);

    final pestanas = _pestanas(u.rol);
    if (_indice >= pestanas.length) _indice = 0;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Expendio Dolores · ${u.rol.etiqueta}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            Text(u.nombre, style: const TextStyle(fontSize: 11, color: gris)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notificaciones',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificacionesPantalla()),
            ),
            icon: Badge(
              isLabelVisible: estado.noLeidas > 0,
              label: Text('${estado.noLeidas}'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          if (u.rol != Rol.repartidor && u.rol != Rol.cliente)
            IconButton(
              tooltip: 'Mi perfil',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PerfilPantalla()),
              ),
              icon: const Icon(Icons.account_circle_outlined),
            ),
        ],
      ),
      body: IndexedStack(
        index: _indice,
        children: [for (final p in pestanas) p.pantalla],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: cambiar,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final p in pestanas)
            NavigationDestination(icon: Icon(p.icono), label: p.etiqueta),
        ],
      ),
    );
  }
}
