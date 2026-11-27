import 'package:flutter/material.dart';

import '../logica/calculos_pedido.dart';
import '../logica/fechas.dart';
import '../modelos/enums.dart';
import '../modelos/pedido.dart';
import 'etiquetas_estado.dart';
import 'tema.dart';

class TarjetaPedido extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onTap;
  final bool mostrarCliente;
  const TarjetaPedido({
    super.key,
    required this.pedido,
    required this.onTap,
    this.mostrarCliente = false,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pedido.folio,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                EtiquetaPedido(pedido.estado),
              ],
            ),
            if (mostrarCliente)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  pedido.clienteNombre,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              '${pedido.piezas} piezas · ${pedido.tipoEntrega.etiqueta}',
              style: const TextStyle(fontSize: 12, color: gris),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatoFechaHora(pedido.fecha),
                    style: const TextStyle(fontSize: 12, color: gris),
                  ),
                ),
                Text(
                  formatearDinero(pedido.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: azul,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Línea de tiempo con los cambios de estado del pedido.
class LineaDeTiempo extends StatelessWidget {
  final List<HistorialEstado> historial;
  const LineaDeTiempo(this.historial, {super.key});

  @override
  Widget build(BuildContext context) {
    final lista = [...historial]..sort((a, b) => a.fecha.compareTo(b.fecha));
    return Column(
      children: [
        for (var i = 0; i < lista.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                          color: colorEstadoPedido(lista[i].estadoNuevo),
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i < lista.length - 1)
                        Expanded(child: Container(width: 2, color: borde)),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lista[i].estadoNuevo.etiqueta,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          formatoFechaHora(lista[i].fecha),
                          style: const TextStyle(fontSize: 11, color: gris),
                        ),
                        if (lista[i].comentario.isNotEmpty)
                          Text(lista[i].comentario),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
