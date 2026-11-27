import 'package:flutter/material.dart';

import '../modelos/enums.dart';
import 'comunes.dart';

Color colorEstadoPedido(EstadoPedido e) => switch (e) {
  EstadoPedido.pendiente => const Color(0xFFB7791F),
  EstadoPedido.confirmado || EstadoPedido.enPreparacion => const Color(0xFF1769AA),
  EstadoPedido.listo => const Color(0xFF0F8A8A),
  EstadoPedido.enCamino => const Color(0xFF7B56A5),
  EstadoPedido.entregado => const Color(0xFF27804A),
  EstadoPedido.entregaIncompleta => const Color(0xFFC47B22),
  EstadoPedido.cancelado => const Color(0xFFC93434),
};

Color colorEstadoAsignacion(EstadoAsignacion e) => switch (e) {
  EstadoAsignacion.asignada => const Color(0xFF1769AA),
  EstadoAsignacion.enCamino => const Color(0xFF7B56A5),
  EstadoAsignacion.finalizada => const Color(0xFF27804A),
  EstadoAsignacion.cancelada => const Color(0xFFC93434),
};

class EtiquetaPedido extends StatelessWidget {
  final EstadoPedido estado;
  const EtiquetaPedido(this.estado, {super.key});
  @override
  Widget build(BuildContext context) =>
      Etiqueta(estado.etiqueta, colorEstadoPedido(estado));
}

class EtiquetaAsignacion extends StatelessWidget {
  final EstadoAsignacion estado;
  const EtiquetaAsignacion(this.estado, {super.key});
  @override
  Widget build(BuildContext context) =>
      Etiqueta(estado.etiqueta, colorEstadoAsignacion(estado));
}
