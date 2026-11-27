import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../logica/permisos.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';
import 'producto_formulario_pantalla.dart';

class ProductoDetallePantalla extends StatefulWidget {
  final String productoId;
  const ProductoDetallePantalla({super.key, required this.productoId});

  @override
  State<ProductoDetallePantalla> createState() =>
      _ProductoDetallePantallaState();
}

class _ProductoDetallePantallaState extends State<ProductoDetallePantalla> {
  int _cantidad = 1;

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final p = e.producto(widget.productoId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const MensajeVacio('El producto ya no existe.'),
      );
    }
    final rol = e.usuario!.rol;
    final enCarrito = e.carrito[p.id] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del producto'),
        actions: [
          if (puedeGestionarCatalogo(rol))
            IconButton(
              tooltip: 'Editar',
              onPressed: () =>
                  irA(context, ProductoFormularioPantalla(producto: p)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ImagenBase64(p.imagenBase64, alto: 220, radio: 18),
          const SizedBox(height: 16),
          Text(
            p.nombre,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
          ),
          Text(e.nombreCategoria(p.categoriaId), style: const TextStyle(color: gris)),
          const SizedBox(height: 8),
          Text(p.descripcion),
          if (p.presentacion.isNotEmpty) Text('Presentación: ${p.presentacion}'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatearDinero(p.precio),
                  style: const TextStyle(
                    fontSize: 26,
                    color: azul,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Etiqueta(
                !p.activo
                    ? 'Dado de baja'
                    : p.disponible
                    ? 'Disponible'
                    : 'No disponible',
                p.vendible ? Colors.green : Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (puedeComprar(rol)) ...[
            if (enCarrito > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Ya tienes $enCarrito en tu carrito.'),
              ),
            Row(
              children: [
                IconButton.outlined(
                  onPressed: _cantidad > 1
                      ? () => setState(() => _cantidad--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$_cantidad',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton.outlined(
                  onPressed: () => setState(() => _cantidad++),
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                Text(
                  formatearDinero(calcularImporte(p.precio, _cantidad)),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BotonPrincipal(
              texto: p.vendible ? 'Agregar al carrito' : 'No disponible',
              icono: Icons.add_shopping_cart,
              onPressed: p.vendible
                  ? () async {
                      final ok = await ejecutar(
                        context,
                        () => e.agregarAlCarritoProducto(p, cantidad: _cantidad),
                        exito: 'Agregado al carrito.',
                      );
                      if (ok && context.mounted) Navigator.pop(context);
                    }
                  : null,
            ),
          ],
          if (puedeGestionarCatalogo(rol))
            OutlinedButton.icon(
              onPressed: () => ejecutar(
                context,
                () => e.cambiarActivoProducto(p),
                exito: p.activo ? 'Producto dado de baja.' : 'Producto reactivado.',
              ),
              icon: Icon(p.activo ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              label: Text(p.activo ? 'Desactivar (baja lógica)' : 'Reactivar'),
            ),
        ],
      ),
    );
  }
}
