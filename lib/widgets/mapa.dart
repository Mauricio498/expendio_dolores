import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import 'comunes.dart';

/// Mapa de OpenStreetMap. Si [alTocar] no es null,
/// el usuario puede tocar para mover el marcador.
class MapaUbicacion extends StatelessWidget {
  final double? latitud;
  final double? longitud;
  final void Function(double lat, double lng)? alTocar;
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
    final punto = latitud != null && longitud != null
        ? LatLng(latitud!, longitud!)
        : null;
    return SizedBox(
      height: alto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: punto ?? LatLng(latitudInicial, longitudInicial),
            initialZoom: 15,
            onTap: alTocar == null
                ? null
                : (_, p) => alTocar!(p.latitude, p.longitude),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'mx.edu.utng.expendio_dolores',
            ),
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
            const SimpleAttributionWidget(
              source: Text('OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Abre Google Maps con la ruta hacia el destino (gratis, usa la app del
/// teléfono). Si no hay coordenadas, busca por el texto de la dirección.
Future<void> abrirRuta(
  BuildContext context, {
  double? latitud,
  double? longitud,
  String? direccion,
}) async {
  final destino = latitud != null && longitud != null
      ? '$latitud,$longitud'
      : Uri.encodeComponent(direccion ?? '');
  final uri = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$destino',
  );
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    mostrarMensaje(context, 'No se pudo abrir el mapa.', error: true);
  }
}

Future<void> llamar(BuildContext context, String telefono) async {
  final ok = await launchUrl(Uri(scheme: 'tel', path: telefono));
  if (!ok && context.mounted) {
    mostrarMensaje(context, 'No se pudo abrir el marcador.', error: true);
  }
}
