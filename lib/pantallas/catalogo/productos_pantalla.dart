import 'package:flutter/material.dart';

import '../../logica/filtros.dart';
import '../../logica/permisos.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tarjeta_producto.dart';
import '../../widgets/tema.dart';
import 'categorias_pantalla.dart';
import 'producto_detalle_pantalla.dart';
import 'producto_formulario_pantalla.dart';

/// Lista de productos con búsqueda y filtros por categoría y disponibilidad.
/// [gestion] = vista del Personal/Administrador (incluye dados de baja).
class ProductosPantalla extends StatefulWidget {
  final bool gestion;
  final String? categoriaInicial;
  final bool conBarra;
  const ProductosPantalla({
    super.key,
    this.gestion = false,
    this.categoriaInicial,
    this.conBarra = false,
  });

  @override
  State<ProductosPantalla> createState() => _ProductosPantallaState();
}

class _ProductosPantallaState extends State<ProductosPantalla> {
  final _buscar = TextEditingController();
  late String? _categoria = widget.categoriaInicial;
  bool _soloDisponibles = false;
  bool _verBajas = false;

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final categorias = e.categorias.where((c) => c.activa).toList();
    if (_categoria != null && !e.categorias.any((c) => c.id == _categoria)) {
      _categoria = null;
    }
    final lista = filtrarProductos(
      e.productos,
      texto: _buscar.text,
      categoriaId: _categoria,
      soloDisponibles: _soloDisponibles,
      incluirInactivos: widget.gestion && _verBajas,
    )..sort((a, b) => a.nombre.compareTo(b.nombre));
    final comprar = e.usuario != null && puedeComprar(e.usuario!.rol);

    return Scaffold(
      appBar: widget.conBarra
          ? AppBar(
              title: Text(
                _categoria == null ? 'Productos' : e.nombreCategoria(_categoria!),
              ),
            )
          : null,
      floatingActionButton: widget.gestion
          ? FloatingActionButton.extended(
              heroTag: 'nuevo-producto',
              onPressed: () => irA(context, const ProductoFormularioPantalla()),
              icon: const Icon(Icons.add),
              label: const Text('Producto'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverList.list(
              children: [
                if (!widget.gestion && !widget.conBarra)
                  Encabezado(
                    'Catálogo',
                    'Busca productos y revisa su disponibilidad.',
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _buscar,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Buscar productos...',
                          isDense: true,
                        ),
                      ),
                    ),
                    if (!widget.gestion)
                      IconButton(
                        tooltip: 'Ver categorías',
                        onPressed: () =>
                            irA(context, const CategoriasPantalla(conBarra: true)),
                        icon: const Icon(Icons.category_outlined),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: const Text('Todas'),
                          selected: _categoria == null,
                          onSelected: (_) => setState(() => _categoria = null),
                        ),
                      ),
                      for (final c in categorias)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(c.nombre),
                            selected: _categoria == c.id,
                            onSelected: (_) => setState(() => _categoria = c.id),
                          ),
                        ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Solo disponibles'),
                      selected: _soloDisponibles,
                      onSelected: (v) => setState(() => _soloDisponibles = v),
                    ),
                    if (widget.gestion)
                      FilterChip(
                        label: const Text('Mostrar dados de baja'),
                        selected: _verBajas,
                        onSelected: (v) => setState(() => _verBajas = v),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${lista.length} productos',
                    style: const TextStyle(color: gris, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          if (lista.isEmpty)
            const SliverToBoxAdapter(
              child: MensajeVacio('No hay productos que coincidan.'),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              sliver: SliverGrid.builder(
                itemCount: lista.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: .66,
                ),
                itemBuilder: (context, i) {
                  final p = lista[i];
                  return TarjetaProducto(
                    producto: p,
                    categoria: e.nombreCategoria(p.categoriaId),
                    onTap: () =>
                        irA(context, ProductoDetallePantalla(productoId: p.id)),
                    onAgregar: comprar
                        ? () => ejecutar(
                            context,
                            () => e.agregarAlCarritoProducto(p),
                            exito: '${p.nombre} agregado al carrito.',
                          )
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
