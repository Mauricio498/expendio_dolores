import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tema.dart';
import 'checkout_pantalla.dart';

/// Productos, cantidades, precio unitario, importe y subtotal. Si un
/// producto deja de estar disponible se marca y no permite continuar.
class CarritoPantalla extends StatelessWidget {
  final bool conBarra;
  const CarritoPantalla({super.key, this.conBarra = false});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final renglones = e.carrito.entries.toList();
    var subtotal = 0.0;
    var hayNoDisponibles = false;
    for (final r in renglones) {
      final p = e.producto(r.key);
      if (p == null || !p.vendible) {
        hayNoDisponibles = true;
      } else {
        subtotal += calcularImporte(p.precio, r.value);
      }
    }
    subtotal = redondear(subtotal);

    return Scaffold(
      appBar: conBarra ? AppBar(title: const Text('Carrito')) : null,
      body: renglones.isEmpty
          ? const MensajeVacio(
              'Tu carrito está vacío.\nAgrega productos desde el catálogo.',
              icono: Icons.shopping_cart_outlined,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Encabezado('Tu carrito', 'Revisa cantidades antes de pedir.'),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        if (await confirmar(context, 'Vaciar carrito',
                                '¿Quitar todos los productos?', aceptar: 'Vaciar') &&
                            context.mounted) {
                          await ejecutar(context, e.vaciarCarrito);
                        }
                      },
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Vaciar'),
                    ),
                  ],
                ),
                if (hayNoDisponibles)
                  Card(
                    color: const Color(0xFFFFF3E0),
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber, color: Colors.orange),
                      title: const Text('Hay productos que ya no están disponibles'),
                      subtitle: const Text('No se cobrarán. Quítalos para continuar.'),
                      trailing: TextButton(
                        onPressed: () async {
                          final quitados = await e.depurarCarrito();
                          if (context.mounted && quitados.isNotEmpty) {
                            mostrarMensaje(context, 'Se quitó: ${quitados.join(', ')}');
                          }
                        },
                        child: const Text('Quitar'),
                      ),
                    ),
                  ),
                for (final r in renglones) _Renglon(productoId: r.key, cantidad: r.value),
                const Divider(height: 28),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Subtotal', style: TextStyle(fontSize: 16)),
                    ),
                    Text(
                      formatearDinero(subtotal),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: azul,
                      ),
                    ),
                  ],
                ),
                const Text(
                  'El costo de envío se calcula en el siguiente paso.',
                  style: TextStyle(color: gris, fontSize: 12),
                ),
                const SizedBox(height: 16),
                BotonPrincipal(
                  texto: 'Continuar al checkout',
                  icono: Icons.shopping_bag_outlined,
                  onPressed: hayNoDisponibles
                      ? null
                      : () => irA(context, const CheckoutPantalla()),
                ),
              ],
            ),
    );
  }
}

class _Renglon extends StatelessWidget {
  final String productoId;
  final int cantidad;
  const _Renglon({required this.productoId, required this.cantidad});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final p = e.producto(productoId);
    final disponible = p != null && p.vendible;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: ImagenBase64(p?.imagenBase64, radio: 10),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p?.nombre ?? 'Producto eliminado',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    disponible
                        ? '${formatearDinero(p.precio)} c/u · '
                              'Importe ${formatearDinero(calcularImporte(p.precio, cantidad))}'
                        : 'No disponible',
                    style: TextStyle(
                      fontSize: 12,
                      color: disponible ? gris : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => ejecutar(
                context,
                () => e.cambiarCantidadCarrito(productoId, cantidad - 1),
              ),
              icon: Icon(cantidad == 1 ? Icons.delete_outline : Icons.remove),
            ),
            Text('$cantidad', style: const TextStyle(fontWeight: FontWeight.w800)),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: disponible
                  ? () => ejecutar(
                      context,
                      () => e.cambiarCantidadCarrito(productoId, cantidad + 1),
                    )
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
