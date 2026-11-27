import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';

/// Consulta de observaciones y evidencias de un pedido (no se editan ni se
/// borran: se conservan como historial).
class ObservacionesYEvidencias extends StatelessWidget {
  final String pedidoId;
  const ObservacionesYEvidencias({super.key, required this.pedidoId});

  void _verFoto(BuildContext context, String base64) => showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(child: ImagenBase64(base64)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final obs = e.observacionesDe(pedidoId);
    final evi = e.evidenciasDe(pedidoId);
    if (obs.isEmpty && evi.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (obs.isNotEmpty) const Seccion('Observaciones'),
        for (final o in obs)
          Card(
            child: ListTile(
              leading: const Icon(Icons.report_outlined, color: Colors.orange),
              title: Text(o.tipo.etiqueta),
              subtitle: Text('${o.descripcion}\n${formatoFechaHora(o.fecha)}'),
              isThreeLine: true,
              trailing: o.fotoBase64 == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.image_outlined),
                      onPressed: () => _verFoto(context, o.fotoBase64!),
                    ),
            ),
          ),
        if (evi.isNotEmpty) const Seccion('Evidencias'),
        for (final v in evi)
          Card(
            child: ListTile(
              leading: SizedBox(
                width: 52,
                height: 52,
                child: ImagenBase64(v.archivoBase64, radio: 8),
              ),
              title: Text(v.descripcion),
              subtitle: Text(
                '${formatoFechaHora(v.fecha)} · ${v.formato.toUpperCase()} '
                '${(v.tamanoBytes / 1024).round()} KB'
                '${v.consentimiento ? ' · con consentimiento' : ''}',
                style: const TextStyle(fontSize: 12, color: gris),
              ),
              onTap: () => _verFoto(context, v.archivoBase64),
            ),
          ),
      ],
    );
  }
}
