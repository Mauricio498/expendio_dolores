import 'package:flutter/material.dart';

import 'app.dart';
import 'datos/inicializacion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final estado = await crearEstado();
  runApp(ExpendioApp(estado: estado));
}
