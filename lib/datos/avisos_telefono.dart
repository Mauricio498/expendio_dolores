import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Muestra avisos en la barra de notificaciones del teléfono.
abstract class AvisosTelefono {
  Future<void> iniciar();
  Future<void> mostrar(int id, String titulo, String mensaje);
}

/// Notificaciones locales. Llegan con la app abierta o en segundo plano;
class AvisosLocales implements AvisosTelefono {
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      'pedidos',
      'Pedidos y entregas',
      channelDescription: 'Cambios de estado de pedidos y entregas',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  @override
  Future<void> iniciar() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  @override
  Future<void> mostrar(int id, String titulo, String mensaje) => _plugin.show(
    id: id,
    title: titulo,
    body: mensaje,
    notificationDetails: _detalles,
  );
}

/// No muestra nada (solo pruebas o si el permiso falla).
class AvisosSilenciosos implements AvisosTelefono {
  const AvisosSilenciosos();
  @override
  Future<void> iniciar() async {}
  @override
  Future<void> mostrar(int id, String titulo, String mensaje) async {}
}