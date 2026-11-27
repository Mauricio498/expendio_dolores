import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../modelos/direccion.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../direcciones/direcciones_pantalla.dart';
import '../pedidos/pedido_detalle_pantalla.dart';

/// Checkout: tipo de entrega, dirección, subtotal, envío y total.
class CheckoutPantalla extends StatefulWidget {
  const CheckoutPantalla({super.key});
  @override
  State<CheckoutPantalla> createState() => _CheckoutPantallaState();
}

class _CheckoutPantallaState extends State<CheckoutPantalla> {
  TipoEntrega _tipo = TipoEntrega.domicilio;
  String? _direccionId;
  bool _enviando = false;

  Future<void> _confirmar(Direccion? direccion) async {
    final e = EstadoScope.leer(context);
    setState(() => _enviando = true);
    try {
      final pedido = await e.confirmarPedido(tipo: _tipo, direccion: direccion);
      if (!mounted) return;
      mostrarMensaje(context, 'Pedido ${pedido.folio} confirmado.');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PedidoDetallePantalla(pedidoId: pedido.id)),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarMensaje(context, '$error', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final direcciones = e.direccionesActivas;
    _direccionId ??= e.direccionPrincipal?.id;
    Direccion? direccion;
    for (final d in direcciones) {
      if (d.id == _direccionId) direccion = d;
    }

    var subtotal = 0.0;
    for (final it in e.carrito.entries) {
      final p = e.producto(it.key);
      if (p != null && p.vendible) subtotal += calcularImporte(p.precio, it.value);
    }
    subtotal = redondear(subtotal);
    final envio = calcularCostoEnvio(_tipo, subtotal);
    final total = calcularTotal(subtotal, envio);
    final listo = e.carrito.isNotEmpty &&
        (_tipo == TipoEntrega.recogidaEstablecimiento || direccion != null);

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmar pedido')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Seccion('¿Cómo quieres recibirlo?'),
          SegmentedButton<TipoEntrega>(
            segments: const [
              ButtonSegment(
                value: TipoEntrega.domicilio,
                icon: Icon(Icons.delivery_dining),
                label: Text('A domicilio'),
              ),
              ButtonSegment(
                value: TipoEntrega.recogidaEstablecimiento,
                icon: Icon(Icons.storefront),
                label: Text('Recoger'),
              ),
            ],
            selected: {_tipo},
            onSelectionChanged: (s) => setState(() => _tipo = s.first),
          ),
          if (_tipo == TipoEntrega.domicilio) ...[
            Seccion(
              'Dirección de entrega',
              accion: TextButton(
                onPressed: () async {
                  final elegida = await Navigator.push<Direccion>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DireccionesPantalla(seleccionar: true),
                    ),
                  );
                  if (elegida != null) setState(() => _direccionId = elegida.id);
                },
                child: Text(direcciones.isEmpty ? 'Agregar' : 'Cambiar'),
              ),
            ),
            if (direccion == null)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.location_off_outlined, color: Colors.orange),
                  title: Text('Agrega o elige una dirección guardada'),
                ),
              )
            else
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: azul),
                  title: Text(direccion.alias),
                  subtitle: Text(direccion.textoCompleto),
                ),
              ),
          ] else
            const Card(
              child: ListTile(
                leading: Icon(Icons.storefront, color: azul),
                title: Text('Recoger en Expendio Dolores'),
                subtitle: Text('Te avisaremos cuando tu pedido esté listo.'),
              ),
            ),
          const Seccion('Resumen'),
          for (final it in e.carrito.entries)
            if (e.producto(it.key) case final p? when p.vendible)
              Dato('${it.value} × ${p.nombre}', formatearDinero(calcularImporte(p.precio, it.value))),
          const Divider(),
          Dato('Subtotal', formatearDinero(subtotal)),
          Dato(
            'Envío',
            envio == 0
                ? (_tipo == TipoEntrega.domicilio ? 'Gratis' : '—')
                : formatearDinero(envio),
          ),
          if (_tipo == TipoEntrega.domicilio && envio > 0)
            Text(
              'Envío gratis en compras desde ${formatearDinero(envioGratisDesde)}.',
              style: const TextStyle(color: gris, fontSize: 12),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              Text(
                formatearDinero(total),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: azul),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'El pago se realiza al recibir tu pedido. Los precios se '
            'verifican al confirmar.',
            style: TextStyle(color: gris, fontSize: 12),
          ),
          const SizedBox(height: 16),
          BotonPrincipal(
            texto: 'Confirmar pedido',
            icono: Icons.check,
            cargando: _enviando,
            onPressed: listo ? () => _confirmar(direccion) : null,
          ),
        ],
      ),
    );
  }
}
