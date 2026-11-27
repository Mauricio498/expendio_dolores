import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/direccion.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/mapa.dart';
import '../../widgets/tema.dart';

/// Alias, calle, número, colonia, ciudad, código postal y ubicación en mapa.
class DireccionFormularioPantalla extends StatefulWidget {
  final Direccion? direccion;
  const DireccionFormularioPantalla({super.key, this.direccion});

  @override
  State<DireccionFormularioPantalla> createState() =>
      _DireccionFormularioPantallaState();
}

class _DireccionFormularioPantallaState
    extends State<DireccionFormularioPantalla> {
  final _form = GlobalKey<FormState>();
  late final _alias = TextEditingController(text: widget.direccion?.alias);
  late final _calle = TextEditingController(text: widget.direccion?.calle);
  late final _numero = TextEditingController(text: widget.direccion?.numero);
  late final _colonia = TextEditingController(text: widget.direccion?.colonia);
  late final _ciudad = TextEditingController(
    text: widget.direccion?.ciudad ?? 'Dolores Hidalgo',
  );
  late final _cp = TextEditingController(
    text: widget.direccion?.codigoPostal ?? '37800',
  );
  late double? _lat = widget.direccion?.latitud;
  late double? _lng = widget.direccion?.longitud;
  late bool _principal = widget.direccion?.principal ?? false;

  @override
  void dispose() {
    for (final c in [_alias, _calle, _numero, _colonia, _ciudad, _cp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final e = EstadoScope.leer(context);
    final d = Direccion(
      id: widget.direccion?.id ?? '',
      usuarioId: e.usuario!.id,
      alias: _alias.text.trim(),
      calle: _calle.text.trim(),
      numero: _numero.text.trim(),
      colonia: _colonia.text.trim(),
      ciudad: _ciudad.text.trim(),
      codigoPostal: _cp.text.trim(),
      latitud: _lat,
      longitud: _lng,
      principal: _principal,
    );
    final ok = await ejecutar(
      context,
      () => e.guardarDireccion(d),
      exito: 'Dirección guardada.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(
      TextEditingController c,
      String etiqueta, {
      String? Function(String?)? validar,
      TextInputType? teclado,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: teclado,
        decoration: InputDecoration(labelText: etiqueta),
        validator: validar ?? (v) => validarRequerido(v, etiqueta),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.direccion == null ? 'Nueva dirección' : 'Editar dirección'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            campo(_alias, 'Alias (Casa, Trabajo...)'),
            campo(_calle, 'Calle'),
            campo(_numero, 'Número'),
            campo(_colonia, 'Colonia'),
            campo(_ciudad, 'Ciudad'),
            campo(
              _cp,
              'Código postal',
              validar: validarCodigoPostal,
              teclado: TextInputType.number,
            ),
            const Text(
              'Ubicación en el mapa',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const Text(
              'Toca el mapa para marcar dónde entregar.',
              style: TextStyle(color: gris, fontSize: 12),
            ),
            const SizedBox(height: 8),
            MapaUbicacion(
              latitud: _lat,
              longitud: _lng,
              alto: 260,
              alTocar: (lat, lng) => setState(() {
                _lat = lat;
                _lng = lng;
              }),
            ),
            if (_lat != null)
              Text(
                'Lat ${_lat!.toStringAsFixed(5)}, Lng ${_lng!.toStringAsFixed(5)}',
                style: const TextStyle(color: gris, fontSize: 11),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dirección principal'),
              value: _principal,
              onChanged: (v) => setState(() => _principal = v),
            ),
            BotonPrincipal(
              texto: 'Guardar dirección',
              icono: Icons.save_outlined,
              onPressed: _guardar,
            ),
          ],
        ),
      ),
    );
  }
}
