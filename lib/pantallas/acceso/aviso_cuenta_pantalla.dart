import 'package:flutter/material.dart';

import '../../modelos/enums.dart';
import '../../modelos/usuario.dart';
import '../../widgets/comunes.dart';
import '../../widgets/tema.dart';
import '../principal/principal_pantalla.dart';

/// Se muestra cuando la cuenta está INACTIVA o SUSPENDIDA: no puede operar.
class AvisoCuentaPantalla extends StatelessWidget {
  final Usuario usuario;
  const AvisoCuentaPantalla({super.key, required this.usuario});

  @override
  Widget build(BuildContext context) {
    final suspendida = usuario.estado == EstadoCuenta.suspendido;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                suspendida ? Icons.block : Icons.pause_circle_outline,
                size: 72,
                color: suspendida ? Colors.red : Colors.orange,
              ),
              const SizedBox(height: 16),
              Text(
                'Cuenta ${usuario.estado.etiqueta.toLowerCase()}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                suspendida
                    ? 'Tu cuenta fue suspendida por la administración. '
                          'Comunícate con el expendio para más información.'
                    : 'Tu cuenta está inactiva. Pide a la administración '
                          'que la active para poder hacer pedidos.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: gris),
              ),
              const SizedBox(height: 24),
              BotonPrincipal(
                texto: 'Cerrar sesión',
                icono: Icons.logout,
                onPressed: () => salirDeLaCuenta(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
