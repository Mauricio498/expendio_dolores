import 'package:flutter/material.dart';

import '../../logica/fechas.dart';
import '../../logica/filtros.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tarjeta_pedido.dart';
import '../reparto/reparto_pantalla.dart';
import 'pedido_detalle_pantalla.dart';

/// "Mis pedidos" para el cliente y "Administración de pedidos" para el
/// Personal y el Administrador. Filtros por estado y fecha.
/// (El estado solo trae los pedidos que cada rol puede ver.)
class PedidosPantalla extends StatefulWidget {
  const PedidosPantalla({super.key});
  @override
  State<PedidosPantalla> createState() => _PedidosPantallaState();
}

class _PedidosPantallaState extends State<PedidosPantalla> {
  EstadoPedido? _estado;
  DateTime? _dia;

  Future<void> _elegirDia() async {
    final hoy = aHoraLocal(ahoraUtc());
    final elegido = await showDatePicker(
      context: context,
      initialDate: _dia ?? hoy,
      firstDate: DateTime(2025),
      lastDate: hoy.add(const Duration(days: 1)),
    );
    // El calendario regresa la medianoche "local"; se pasa a mediodía UTC
    // del mismo día local para compararlo con mismoDiaLocal().
    if (elegido != null) {
      setState(
        () => _dia = DateTime.utc(elegido.year, elegido.month, elegido.day, 18),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final esCliente = e.usuario!.rol == Rol.cliente;
    final lista = filtrarPedidos(e.pedidos, estado: _estado, dia: _dia);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Encabezado(
                  esCliente ? 'Mis pedidos' : 'Administración de pedidos',
                  esCliente
                      ? 'Consulta el estado de tus compras.'
                      : 'Filtra y actualiza los pedidos del expendio.',
                ),
              ),
              if (!esCliente)
                IconButton.filledTonal(
                  tooltip: 'Asignaciones de reparto',
                  onPressed: () =>
                      irA(context, const RepartoPantalla(conBarra: true)),
                  icon: const Icon(Icons.local_shipping_outlined),
                ),
            ],
          ),
          DropdownButtonFormField<EstadoPedido?>(
            initialValue: _estado,
            isDense: true,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Estado'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Todos')),
              for (final s in EstadoPedido.values)
                DropdownMenuItem(
                  value: s,
                  child: Text(s.etiqueta, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _estado = v),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  _dia == null ? 'Cualquier fecha' : formatoFecha(_dia!),
                ),
                onPressed: _elegirDia,
              ),
              if (_dia != null)
                ActionChip(
                  avatar: const Icon(Icons.close, size: 16),
                  label: const Text('Quitar fecha'),
                  onPressed: () => setState(() => _dia = null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (lista.isEmpty)
            const MensajeVacio('No hay pedidos con esos filtros.')
          else
            for (final p in lista)
              TarjetaPedido(
                pedido: p,
                mostrarCliente: !esCliente,
                onTap: () =>
                    irA(context, PedidoDetallePantalla(pedidoId: p.id)),
              ),
        ],
      ),
    );
  }
}
