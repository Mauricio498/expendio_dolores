import 'package:flutter/material.dart';

import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../direcciones/direcciones_pantalla.dart';
import '../notificaciones/notificaciones_pantalla.dart';
import '../usuarios/perfil_pantalla.dart';
import 'principal_pantalla.dart';

/// Pestaña "Más" del cliente: direcciones, notificaciones y perfil.
class MenuClientePantalla extends StatelessWidget {
  const MenuClientePantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = EstadoScope.de(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Encabezado('Más opciones', 'Tus datos y avisos.'),
        TarjetaNavegacion(
          'Direcciones',
          '${estado.direccionesActivas.length} guardadas',
          Icons.location_on_outlined,
          () => irA(context, const DireccionesPantalla()),
        ),
        TarjetaNavegacion(
          'Notificaciones',
          '${estado.noLeidas} sin leer',
          Icons.notifications_outlined,
          () => irA(context, const NotificacionesPantalla()),
        ),
        TarjetaNavegacion(
          'Mi perfil',
          'Datos, contraseña y cierre de sesión',
          Icons.person_outline,
          () => irA(context, const PerfilPantalla()),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => salirDeLaCuenta(context),
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
