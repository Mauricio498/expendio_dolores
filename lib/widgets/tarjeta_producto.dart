import 'package:flutter/material.dart';

import '../logica/calculos_pedido.dart';
import '../modelos/catalogo.dart';
import 'imagenes.dart';
import 'tema.dart';

class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final String categoria;
  final VoidCallback onTap;

  /// null = no se muestra el botón (o el producto no está disponible).
  final VoidCallback? onAgregar;
  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.categoria,
    required this.onTap,
    this.onAgregar,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Opacity(
              opacity: producto.vendible ? 1 : .45,
              child: ImagenBase64(producto.imagenBase64),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Text(
                  producto.descripcion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: gris, fontSize: 10),
                ),
                Text(
                  !producto.activo
                      ? 'Dado de baja'
                      : producto.disponible
                      ? categoria
                      : 'No disponible',
                  style: TextStyle(
                    fontSize: 10,
                    color: producto.vendible ? gris : Colors.red.shade700,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatearDinero(producto.precio),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: azul,
                        ),
                      ),
                    ),
                    if (onAgregar != null)
                      IconButton(
                        tooltip: 'Agregar al carrito',
                        visualDensity: VisualDensity.compact,
                        onPressed: producto.vendible ? onAgregar : null,
                        icon: const Icon(Icons.add_shopping_cart, size: 20),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
