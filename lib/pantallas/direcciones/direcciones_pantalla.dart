import 'package:flutter/material.dart';

import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import 'direccion_formulario_pantalla.dart';

/// Lista de direcciones del cliente. Con [seleccionar] = true regresa la
/// dirección elegida (se usa desde el checkout).
class DireccionesPantalla extends StatelessWidget {
  final bool seleccionar;
  const DireccionesPantalla({super.key, this.seleccionar = false});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final lista = e.direccionesActivas;
    return Scaffold(
      appBar: AppBar(
        title: Text(seleccionar ? 'Elige una dirección' : 'Mis direcciones'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => irA(context, const DireccionFormularioPantalla()),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Nueva'),
      ),
      body: lista.isEmpty
          ? const MensajeVacio(
              'Aún no tienes direcciones guardadas.',
              icono: Icons.location_off_outlined,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final d in lista)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        d.principal ? Icons.home : Icons.location_on_outlined,
                        color: azul,
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              d.alias,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (d.principal) ...[
                            const SizedBox(width: 6),
                            const Etiqueta('Principal', azul),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        '${d.calle} ${d.numero}\n${d.colonia}, ${d.ciudad}',
                      ),
                      isThreeLine: true,
                      onTap: seleccionar
                          ? () => Navigator.pop(context, d)
                          : () => irA(
                              context,
                              DireccionFormularioPantalla(direccion: d),
                            ),
                      trailing: seleccionar
                          ? const Icon(Icons.chevron_right)
                          : IconButton(
                              tooltip: 'Eliminar',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                if (await confirmar(
                                      context,
                                      'Eliminar dirección',
                                      '¿Eliminar "${d.alias}"? Si ya la usaste en '
                                          'pedidos, se conserva en su historial.',
                                      aceptar: 'Eliminar',
                                    ) &&
                                    context.mounted) {
                                  await ejecutar(
                                    context,
                                    () => e.eliminarDireccion(d),
                                    exito: 'Dirección eliminada.',
                                  );
                                }
                              },
                            ),
                    ),
                  ),
              ],
            ),
    );
  }
}
