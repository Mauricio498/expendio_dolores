
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import 'comunes.dart';

/// =======================================================
/// WIDGET: MAPA DE UBICACIÓN
/// =======================================================

/// Este widget permite mostrar un mapa interactivo utilizando
/// OpenStreetMap.
///
/// Puede recibir unas coordenadas para mostrar un marcador
/// en una ubicación específica. También permite que el usuario
/// seleccione otro punto tocando directamente sobre el mapa.
class MapaUbicacion extends StatelessWidget {

  // Coordenadas de la ubicación que se desea mostrar.
  final double? latitud;
  final double? longitud;

  // Función que se ejecuta cuando el usuario toca el mapa.
  // Devuelve las coordenadas del punto seleccionado.
  final void Function(double lat, double lng)? alTocar;

  // Altura del mapa. Permite adaptar su tamaño según la pantalla.
  final double alto;

  const MapaUbicacion({
    super.key,
    this.latitud,
    this.longitud,
    this.alTocar,
    this.alto = 220,
  });

  @override
  Widget build(BuildContext context) {

    // Si se reciben ambas coordenadas, se crea un punto
    // geográfico que posteriormente se utilizará para
    // centrar el mapa y colocar el marcador.
    final punto = latitud != null && longitud != null
        ? LatLng(latitud!, longitud!)
        : null;

    return SizedBox(
      height: alto,
      child: ClipRRect(
        // Redondea las esquinas del mapa para integrarlo
        // visualmente con el diseño de la aplicación.
        borderRadius: BorderRadius.circular(14),

        child: FlutterMap(
          options: MapOptions(

            // El mapa comienza centrado en la ubicación recibida.
            // Si no hay coordenadas, utiliza una ubicación inicial
            // definida en el archivo de configuración.
            initialCenter: punto ?? LatLng(latitudInicial, longitudInicial),

            // Define el nivel de acercamiento inicial del mapa.
            initialZoom: 15,

            // Permite seleccionar una ubicación tocando el mapa.
            // Si no se proporciona la función alTocar, esta opción
            // queda desactivada.
            onTap: alTocar == null
                ? null
                : (_, p) => alTocar!(p.latitude, p.longitude),
          ),

          children: [

            // Carga los mosaicos del mapa desde OpenStreetMap.
            // Estos mosaicos son las imágenes que forman el mapa
            // y permiten visualizar calles, caminos y lugares.
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'mx.edu.utng.expendio_dolores',
            ),

            // Si existen coordenadas, muestra un marcador rojo
            // para identificar visualmente el punto seleccionado.
            if (punto != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: punto,
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),

            // Muestra los créditos correspondientes a OpenStreetMap,
            // reconociendo la fuente de los datos cartográficos.
            const SimpleAttributionWidget(
              source: Text('OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
    );
  }
}

/// =======================================================
/// FUNCIÓN: ABRIR RUTA EN GOOGLE MAPS
/// =======================================================

/// Esta función facilita la navegación hacia el domicilio
/// registrado por el cliente.
///
/// Recibe las coordenadas y la dirección del destino.
/// Si existen coordenadas, las utiliza como referencia principal.
/// De lo contrario, realiza la búsqueda mediante la dirección escrita.
Future<void> abrirRuta(
  BuildContext context, {
  double? latitud,
  double? longitud,
  String? direccion,
}) async {

  // Construye el destino que se enviará a Google Maps.
  // Las coordenadas tienen prioridad sobre el texto de la dirección.
  final destino = latitud != null && longitud != null
      ? '$latitud,$longitud'
      : Uri.encodeComponent(direccion ?? '');

  // Construye la dirección web que Google Maps utiliza
  // para generar una ruta hacia el destino indicado.
  final uri = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$destino',
  );

  // Intenta abrir Google Maps mediante una aplicación externa.
  // Esto permite utilizar la navegación del teléfono sin
  // implementar un sistema de mapas propio dentro de Expendio Dolores.
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

  // Si no fue posible abrir el mapa, muestra un mensaje de error.
  // context.mounted verifica que la pantalla siga activa antes
  // de intentar mostrar el mensaje.
  if (!ok && context.mounted) {
    mostrarMensaje(context, 'No se pudo abrir el mapa.', error: true);
  }
}

/// =======================================================
/// FUNCIÓN: REALIZAR UNA LLAMADA TELEFÓNICA
/// =======================================================

/// Permite iniciar una llamada al número de teléfono proporcionado.
/// Puede utilizarse para facilitar la comunicación con el cliente
/// durante el proceso de entrega.
Future<void> llamar(BuildContext context, String telefono) async {

  // Genera una solicitud para abrir el marcador telefónico
  // del dispositivo con el número indicado.
  final ok = await launchUrl(Uri(scheme: 'tel', path: telefono));

  // Si el dispositivo no puede abrir el marcador,
  // informa al usuario mediante un mensaje.
  if (!ok && context.mounted) {
    mostrarMensaje(context, 'No se pudo abrir el marcador.', error: true);
  }
}