import 'package:flutter/material.dart';

import '../../logica/estados_asignacion.dart';
import '../../modelos/enums.dart';
import '../../modelos/pedido.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tarjeta_pedido.dart';
import '../catalogo/producto_formulario_pantalla.dart';
import '../pedidos/pedido_detalle_pantalla.dart';
import '../principal/principal_pantalla.dart';

class DashboardPersonal extends StatelessWidget {
  const DashboardPersonal({super.key});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    List<Pedido> con(EstadoPedido estado) =>
        e.pedidos.where((p) => p.estado == estado).toList();
    final nuevos = con(EstadoPedido.pendiente);
    final preparacion = [
      ...con(EstadoPedido.confirmado),
      ...con(EstadoPedido.enPreparacion),
    ];
    final listos = con(EstadoPedido.listo);
    final noDisponibles = e.productos
        .where((p) => p.activo && !p.disponible)
        .toList();
    final porAsignar = pedidosPorAsignar(e.pedidos, e.asignaciones);

    Widget lista(List<Pedido> pedidos, String vacio) => pedidos.isEmpty
        ? MensajeVacio(vacio)
        : Column(
            children: [
              for (final p in pedidos.take(5))
                TarjetaPedido(
                  pedido: p,
                  mostrarCliente: true,
                  onTap: () => irA(context, PedidoDetallePantalla(pedidoId: p.id)),
                ),
            ],
          );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Encabezado('Panel del personal', 'Pedidos del expendio en tiempo real.'),
        RejillaMetricas([
          Metrica('Nuevos por confirmar', '${nuevos.length}', Icons.fiber_new, color: Colors.orange),
          Metrica('En preparación', '${preparacion.length}', Icons.soup_kitchen_outlined),
          Metrica('Listos', '${listos.length}', Icons.check_circle_outline, color: Colors.teal),
          Metrica('Por asignar', '${porAsignar.length}', Icons.local_shipping_outlined, color: Colors.purple),
        ]),
        Seccion(
          'Listos para entrega o recogida',
          accion: TextButton(
            onPressed: () => PrincipalPantalla.irAPestana(context, 3),
            child: const Text('Reparto'),
          ),
        ),
        lista(listos, 'No hay pedidos listos.'),
        const Seccion('Nuevos por confirmar'),
        lista(nuevos, 'No hay pedidos nuevos.'),
        const Seccion('En preparación'),
        lista(preparacion, 'Nada en preparación.'),
        const Seccion('Productos no disponibles'),
        if (noDisponibles.isEmpty)
          const MensajeVacio('Todos los productos están disponibles.')
        else
          for (final p in noDisponibles)
            Card(
              child: ListTile(
                leading: const Icon(Icons.remove_shopping_cart_outlined, color: Colors.red),
                title: Text(p.nombre),
                subtitle: Text(e.nombreCategoria(p.categoriaId)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => irA(context, ProductoFormularioPantalla(producto: p)),
              ),
            ),
      ],
    );
  }
}
