import 'package:flutter/material.dart';

import '../../logica/calculos_pedido.dart';
import '../../logica/fechas.dart';
import '../../logica/reportes.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../principal/principal_pantalla.dart';
import '../reparto/reparto_pantalla.dart';

class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final r = resumenDelDia(e.pedidos, e.asignaciones, ahoraUtc());
    final repartidores = e.usuarios.where((u) => u.rol == Rol.repartidor);
    final suspendidos = e.usuarios.where((u) => u.estado != EstadoCuenta.activo);
    final incidencias = e.observaciones.length +
        e.asignaciones
            .where(
              (a) =>
                  a.resultado != null && a.resultado != ResultadoEntrega.entregada,
            )
            .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Encabezado('Panel de administración', 'Resumen de hoy · ${formatoFecha(ahoraUtc())}'),
        const Seccion('Hoy'),
        RejillaMetricas([
          Metrica('Pedidos del día', '${r.pedidos}', Icons.receipt_long),
          Metrica('Ventas del día', formatearDinero(r.ventas), Icons.payments_outlined, color: Colors.green),
          Metrica('Entregas completas', '${r.entregasFinalizadas}', Icons.task_alt, color: Colors.teal),
          Metrica('Entregas con problema', '${r.entregasIncompletas}', Icons.report_problem_outlined, color: Colors.orange),
        ]),
        const Seccion('Personas e incidencias'),
        RejillaMetricas([
          Metrica('Usuarios', '${e.usuarios.length}', Icons.people_outline),
          Metrica(
            'Repartidores activos',
            '${repartidores.where((u) => u.estado == EstadoCuenta.activo).length}',
            Icons.two_wheeler,
            color: Colors.purple,
          ),
          Metrica('Cuentas no activas', '${suspendidos.length}', Icons.block, color: Colors.red),
          Metrica('Incidencias de entrega', '$incidencias', Icons.report_outlined, color: Colors.orange),
        ]),
        const Seccion('Administración'),
        TarjetaNavegacion('Usuarios y roles', 'Crear, editar, activar o suspender', Icons.manage_accounts_outlined,
            () => PrincipalPantalla.irAPestana(context, 1)),
        TarjetaNavegacion('Categorías y productos', 'Catálogo del expendio', Icons.inventory_2_outlined,
            () => PrincipalPantalla.irAPestana(context, 2)),
        TarjetaNavegacion('Pedidos', 'Consultar y actualizar estados', Icons.receipt_long_outlined,
            () => PrincipalPantalla.irAPestana(context, 3)),
        TarjetaNavegacion('Asignaciones de reparto', 'Pedidos por asignar y repartidores', Icons.local_shipping_outlined,
            () => irA(context, const RepartoPantalla(conBarra: true))),
        TarjetaNavegacion('Incidencias y reportes', 'Observaciones y entregas fallidas', Icons.report_outlined,
            () => PrincipalPantalla.irAPestana(context, 4)),
      ],
    );
  }
}
