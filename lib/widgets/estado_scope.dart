import 'package:flutter/widgets.dart';

import '../estado/app_estado.dart';

/// Comparte el [AppEstado] con todas las pantallas (sin paquetes extra).
/// `EstadoScope.de(context)` reconstruye el widget cuando cambian los datos;
/// `EstadoScope.leer(context)` solo lo obtiene (para usar en botones).
class EstadoScope extends InheritedNotifier<AppEstado> {
  const EstadoScope({
    super.key,
    required AppEstado estado,
    required super.child,
  }) : super(notifier: estado);

  static AppEstado de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstadoScope>()!.notifier!;

  static AppEstado leer(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EstadoScope>()!.notifier!;
}
