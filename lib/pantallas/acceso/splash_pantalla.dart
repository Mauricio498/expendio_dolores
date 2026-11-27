import 'package:flutter/material.dart';

import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../principal/principal_pantalla.dart';
import 'inicio_sesion_pantalla.dart';

/// Muestra la marca mientras inicia y decide: sesión activa → Dashboard,
/// sin sesión → Inicio de sesión.
class SplashPantalla extends StatefulWidget {
  const SplashPantalla({super.key});
  @override
  State<SplashPantalla> createState() => _SplashPantallaState();
}

class _SplashPantallaState extends State<SplashPantalla> {
  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    final estado = EstadoScope.leer(context);
    final resultados = await Future.wait([
      estado.restaurarSesion(),
      Future<bool>.delayed(const Duration(milliseconds: 1500), () => true),
    ]);
    if (!mounted) return;
    final haySesion = resultados.first;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => haySesion
            ? const PrincipalPantalla()
            : const InicioSesionPantalla(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: azul,
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.storefront, size: 64, color: azul),
          ),
          const SizedBox(height: 24),
          const Text(
            'Expendio Dolores',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'PedidoLocal · pan y productos de panificación',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 36),
          const CircularProgressIndicator(color: Colors.white),
        ],
      ),
    ),
  );
}
