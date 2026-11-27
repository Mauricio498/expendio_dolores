import 'package:flutter/material.dart';

import '../../logica/permisos.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import 'categoria_formulario_pantalla.dart';
import 'productos_pantalla.dart';

/// Lista de categorías: nombre, descripción y estado. Tocar una muestra sus
/// productos. El Personal y el Administrador pueden crear, editar,
/// desactivar y eliminar (solo si no tiene productos).
class CategoriasPantalla extends StatelessWidget {
  final bool conBarra;
  const CategoriasPantalla({super.key, this.conBarra = false});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final gestion = puedeGestionarCatalogo(e.usuario!.rol);
    final lista = e.categorias
        .where((c) => gestion || c.activa)
        .toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));

    return Scaffold(
      appBar: conBarra ? AppBar(title: const Text('Categorías')) : null,
      floatingActionButton: gestion
          ? FloatingActionButton.extended(
              heroTag: 'nueva-categoria',
              onPressed: () => irA(context, const CategoriaFormularioPantalla()),
              icon: const Icon(Icons.add),
              label: const Text('Categoría'),
            )
          : null,
      body: lista.isEmpty
          ? const MensajeVacio('No hay categorías.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final c in lista)
                  Card(
                    child: ListTile(
                      title: Text(
                        c.nombre,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${c.descripcion}\n'
                        '${e.productos.where((p) => p.categoriaId == c.id && p.activo).length} productos',
                      ),
                      isThreeLine: true,
                      leading: Etiqueta(
                        c.activa ? 'Activa' : 'Inactiva',
                        c.activa ? Colors.green : Colors.grey,
                      ),
                      onTap: () => irA(
                        context,
                        ProductosPantalla(
                          categoriaInicial: c.id,
                          conBarra: true,
                          gestion: gestion,
                        ),
                      ),
                      trailing: gestion
                          ? PopupMenuButton<String>(
                              onSelected: (op) async {
                                switch (op) {
                                  case 'editar':
                                    irA(context, CategoriaFormularioPantalla(categoria: c));
                                  case 'estado':
                                    await ejecutar(context, () => e.cambiarActivaCategoria(c));
                                  case 'eliminar':
                                    if (await confirmar(context, 'Eliminar categoría',
                                        '¿Eliminar "${c.nombre}"? Esta acción no se puede deshacer.',
                                        aceptar: 'Eliminar') && context.mounted) {
                                      await ejecutar(context, () => e.eliminarCategoria(c),
                                          exito: 'Categoría eliminada.');
                                    }
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(value: 'editar', child: Text('Editar')),
                                PopupMenuItem(
                                  value: 'estado',
                                  child: Text(c.activa ? 'Desactivar' : 'Activar'),
                                ),
                                PopupMenuItem(
                                  value: 'eliminar',
                                  enabled: !e.categoriaTieneProductos(c.id),
                                  child: const Text('Eliminar (sin productos)'),
                                ),
                              ],
                            )
                          : const Icon(Icons.chevron_right),
                    ),
                  ),
              ],
            ),
    );
  }
}
