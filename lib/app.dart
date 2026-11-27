import 'package:flutter/material.dart';

import 'estado/app_estado.dart';
import 'pantallas/acceso/splash_pantalla.dart';
import 'widgets/estado_scope.dart';
import 'widgets/tema.dart';

class ExpendioApp extends StatelessWidget {
  final AppEstado estado;
  const ExpendioApp({super.key, required this.estado});

  @override
  Widget build(BuildContext context) => EstadoScope(
    estado: estado,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expendio Dolores',
      theme: construirTema(),
      home: const SplashPantalla(),
    ),
  );
}
