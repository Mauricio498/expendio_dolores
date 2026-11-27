import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../logica/fechas.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';
import '../../widgets/tarjeta_pedido.dart';
import '../../widgets/tema.dart';
import '../catalogo/producto_detalle_pantalla.dart';
import '../direcciones/direcciones_pantalla.dart';
import '../notificaciones/notificaciones_pantalla.dart';
import '../pedidos/pedido_detalle_pantalla.dart';
import '../principal/principal_pantalla.dart';

class DashboardCliente extends StatelessWidget {
  const DashboardCliente({super.key});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final activos = e.pedidos.where((p) => !p.estado.esFinal).toList();
    final destacados = e.productos.where((p) => p.vendible).take(8).toList();
    final recientes = e.notificaciones.take(3).toList();
    final subtotalCarrito = e.carrito.entries.fold<double>(0, (s, it) {
      final p = e.producto(it.key);
      return p == null ? s : s + calcularImporte(p.precio, it.value);
    });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Encabezado(
          '¡Hola, ${e.usuario?.nombre.split(' ').first ?? ''}!',
          'Tu expendio local, ahora desde el celular.',
        ),
        const Seccion('Pedido activo'),
        if (activos.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.receipt_long_outlined),
              title: Text('No tienes pedidos en curso'),
            ),
          )
        else
          TarjetaPedido(
            pedido: activos.first,
            onTap: () =>
                irA(context, PedidoDetallePantalla(pedidoId: activos.first.id)),
          ),
        Seccion(
          'Productos destacados',
          accion: TextButton(
            onPressed: () => PrincipalPantalla.irAPestana(context, 1),
            child: const Text('Ver catálogo'),
          ),
        ),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: destacados.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final p = destacados[i];
              return SizedBox(
                width: 120,
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        irA(context, ProductoDetallePantalla(productoId: p.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: ImagenBase64(p.imagenBase64)),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            p.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                          child: Text(
                            formatearDinero(p.precio),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: azul,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const Seccion('Tu cuenta'),
        TarjetaNavegacion(
          'Mi carrito',
          '${e.piezasEnCarrito} piezas · ${formatearDinero(subtotalCarrito)}',
          Icons.shopping_cart_outlined,
          () => PrincipalPantalla.irAPestana(context, 2),
        ),
        TarjetaNavegacion(
          'Direcciones guardadas',
          e.direccionPrincipal == null
              ? 'Agrega una dirección para entregas a domicilio'
              : 'Principal: ${e.direccionPrincipal!.alias} · '
                    '${e.direccionesActivas.length} en total',
          Icons.location_on_outlined,
          () => irA(context, const DireccionesPantalla()),
        ),
        Seccion(
          'Notificaciones recientes',
          accion: TextButton(
            onPressed: () => irA(context, const NotificacionesPantalla()),
            child: const Text('Ver todas'),
          ),
        ),
        if (recientes.isEmpty)
          const MensajeVacio('Sin notificaciones.')
        else
          for (final n in recientes)
            Card(
              child: ListTile(
                leading: Icon(
                  n.leida ? Icons.notifications_none : Icons.notifications_active,
                  color: n.leida ? gris : azul,
                ),
                title: Text(n.mensaje),
                subtitle: Text(formatoFechaHora(n.fecha)),
                onTap: n.pedidoId == null
                    ? null
                    : () {
                        e.marcarLeida(n);
                        irA(
                          context,
                          PedidoDetallePantalla(pedidoId: n.pedidoId!),
                        );
                      },
              ),
            ),
      ],
    );
  }
}
