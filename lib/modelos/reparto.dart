import 'conversion.dart';
import 'enums.dart';

/// Asignación de un pedido a domicilio a un repartidor.
class AsignacionReparto {
  final String id;
  final String pedidoId;
  final String folio;
  final String repartidorId;
  final String repartidorNombre;
  final DateTime fechaAsignacion;
  final DateTime fechaEntrega;
  final String observaciones;
  final EstadoAsignacion estado;
  final DateTime? horaSalida;
  final DateTime? horaEntrega;
  final ResultadoEntrega? resultado;
  final String comentarioCierre;

  const AsignacionReparto({
    required this.id,
    required this.pedidoId,
    required this.folio,
    required this.repartidorId,
    required this.repartidorNombre,
    required this.fechaAsignacion,
    required this.fechaEntrega,
    required this.estado,
    this.observaciones = '',
    this.horaSalida,
    this.horaEntrega,
    this.resultado,
    this.comentarioCierre = '',
  });

  bool get vigente =>
      estado == EstadoAsignacion.asignada || estado == EstadoAsignacion.enCamino;

  AsignacionReparto copyWith({
    String? repartidorId,
    String? repartidorNombre,
    DateTime? fechaEntrega,
    String? observaciones,
    EstadoAsignacion? estado,
    DateTime? horaSalida,
    DateTime? horaEntrega,
    ResultadoEntrega? resultado,
    String? comentarioCierre,
  }) => AsignacionReparto(
    id: id,
    pedidoId: pedidoId,
    folio: folio,
    repartidorId: repartidorId ?? this.repartidorId,
    repartidorNombre: repartidorNombre ?? this.repartidorNombre,
    fechaAsignacion: fechaAsignacion,
    fechaEntrega: fechaEntrega ?? this.fechaEntrega,
    observaciones: observaciones ?? this.observaciones,
    estado: estado ?? this.estado,
    horaSalida: horaSalida ?? this.horaSalida,
    horaEntrega: horaEntrega ?? this.horaEntrega,
    resultado: resultado ?? this.resultado,
    comentarioCierre: comentarioCierre ?? this.comentarioCierre,
  );

  Map<String, dynamic> toMap() => {
    'pedidoId': pedidoId,
    'folio': folio,
    'repartidorId': repartidorId,
    'repartidorNombre': repartidorNombre,
    'fechaAsignacion': fechaAMapa(fechaAsignacion),
    'fechaEntrega': fechaAMapa(fechaEntrega),
    'observaciones': observaciones,
    'estado': estado.name,
    'horaSalida': fechaAMapa(horaSalida),
    'horaEntrega': fechaAMapa(horaEntrega),
    'resultado': resultado?.name,
    'comentarioCierre': comentarioCierre,
  };

  factory AsignacionReparto.fromMap(String id, Map<String, dynamic> m) =>
      AsignacionReparto(
        id: id,
        pedidoId: textoDesde(m['pedidoId']),
        folio: textoDesde(m['folio']),
        repartidorId: textoDesde(m['repartidorId']),
        repartidorNombre: textoDesde(m['repartidorNombre']),
        fechaAsignacion:
            fechaDesde(m['fechaAsignacion']) ?? DateTime.now().toUtc(),
        fechaEntrega: fechaDesde(m['fechaEntrega']) ?? DateTime.now().toUtc(),
        observaciones: textoDesde(m['observaciones']),
        estado: enumDesde(
          EstadoAsignacion.values,
          m['estado'],
          EstadoAsignacion.asignada,
        ),
        horaSalida: fechaDesde(m['horaSalida']),
        horaEntrega: fechaDesde(m['horaEntrega']),
        resultado: m['resultado'] == null
            ? null
            : enumDesde(
                ResultadoEntrega.values,
                m['resultado'],
                ResultadoEntrega.entregada,
              ),
        comentarioCierre: textoDesde(m['comentarioCierre']),
      );
}

/// Incidencia que registra el repartidor durante la entrega.
class Observacion {
  final String id;
  final String pedidoId;
  final String asignacionId;
  final String repartidorId;
  final TipoObservacion tipo;
  final String descripcion;
  final String? fotoBase64;
  final DateTime fecha;

  const Observacion({
    required this.id,
    required this.pedidoId,
    required this.asignacionId,
    required this.repartidorId,
    required this.tipo,
    required this.descripcion,
    required this.fecha,
    this.fotoBase64,
  });

  Map<String, dynamic> toMap() => {
    'pedidoId': pedidoId,
    'asignacionId': asignacionId,
    'repartidorId': repartidorId,
    'tipo': tipo.name,
    'descripcion': descripcion,
    'fotoBase64': fotoBase64,
    'fecha': fechaAMapa(fecha),
  };

  factory Observacion.fromMap(String id, Map<String, dynamic> m) => Observacion(
    id: id,
    pedidoId: textoDesde(m['pedidoId']),
    asignacionId: textoDesde(m['asignacionId']),
    repartidorId: textoDesde(m['repartidorId']),
    tipo: enumDesde(TipoObservacion.values, m['tipo'], TipoObservacion.otro),
    descripcion: textoDesde(m['descripcion']),
    fotoBase64: m['fotoBase64'] as String?,
    fecha: fechaDesde(m['fecha']) ?? DateTime.now().toUtc(),
  );
}

/// Evidencia de entrega (fotografía). Reemplaza a "TipoFotoEvidencia".
class Evidencia {
  final String id;
  final String pedidoId;
  final String asignacionId;
  final String repartidorId;
  final String formato; // jpg, jpeg o png
  final int tamanoBytes;
  final String descripcion;
  final String archivoBase64;
  final bool consentimiento;
  final DateTime fecha;

  const Evidencia({
    required this.id,
    required this.pedidoId,
    required this.asignacionId,
    required this.repartidorId,
    required this.formato,
    required this.tamanoBytes,
    required this.descripcion,
    required this.archivoBase64,
    required this.consentimiento,
    required this.fecha,
  });

  Map<String, dynamic> toMap() => {
    'pedidoId': pedidoId,
    'asignacionId': asignacionId,
    'repartidorId': repartidorId,
    'formato': formato,
    'tamanoBytes': tamanoBytes,
    'descripcion': descripcion,
    'archivoBase64': archivoBase64,
    'consentimiento': consentimiento,
    'fecha': fechaAMapa(fecha),
  };

  factory Evidencia.fromMap(String id, Map<String, dynamic> m) => Evidencia(
    id: id,
    pedidoId: textoDesde(m['pedidoId']),
    asignacionId: textoDesde(m['asignacionId']),
    repartidorId: textoDesde(m['repartidorId']),
    formato: textoDesde(m['formato']),
    tamanoBytes: (m['tamanoBytes'] as num?)?.toInt() ?? 0,
    descripcion: textoDesde(m['descripcion']),
    archivoBase64: textoDesde(m['archivoBase64']),
    consentimiento: m['consentimiento'] == true,
    fecha: fechaDesde(m['fecha']) ?? DateTime.now().toUtc(),
  );
}
