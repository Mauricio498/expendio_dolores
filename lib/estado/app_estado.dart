import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../datos/base_datos.dart';
import '../datos/datos_ejemplo.dart';
import '../logica/calculos_pedido.dart';
import '../logica/carrito_logica.dart';
import '../logica/estados_asignacion.dart';
import '../logica/estados_pedido.dart';
import '../logica/fechas.dart';
import '../logica/permisos.dart';
import '../logica/validaciones.dart';
import '../modelos/catalogo.dart';
import '../modelos/direccion.dart';
import '../modelos/enums.dart';
import '../modelos/error_negocio.dart';
import '../modelos/notificacion.dart';
import '../modelos/pedido.dart';
import '../modelos/reparto.dart';
import '../modelos/usuario.dart';
import '../datos/avisos_telefono.dart';
import '../logica/avisos.dart';

/// Estado global de la app. Las pantallas leen las listas y llaman a los
/// métodos; las reglas viven en lib/logica y los datos en lib/datos.
class AppEstado extends ChangeNotifier {
    AppEstado({
    required this.db,
    required this.auth,
    required this.modoDemo,
    this.avisos = const AvisosSilenciosos(),
  });

  final BaseDatos db;
  final ServicioAutenticacion auth;
  final bool modoDemo;
  final AvisosTelefono avisos;

  // Avisos en la barra del teléfono
  final Set<String> _avisadas = {};
  bool _primeraCargaAvisos = true;

  Usuario? usuario;
  List<Usuario> usuarios = [];
  List<Categoria> categorias = [];
  List<Producto> productos = [];
  List<Pedido> pedidos = [];
  List<AsignacionReparto> asignaciones = [];
  List<Direccion> direcciones = [];
  List<Notificacion> notificaciones = [];
  List<Observacion> observaciones = [];
  List<Evidencia> evidencias = [];
  Map<String, int> carrito = {};

  final List<StreamSubscription<dynamic>> _suscripciones = [];

  // ---------------------------------------------------------------- lecturas

  Usuario get _yo {
    final u = usuario;
    if (u == null) throw const ErrorNegocio('Inicia sesión de nuevo.');
    if (!puedeOperar(u)) {
      throw const ErrorNegocio('Tu cuenta no está activa.');
    }
    return u;
  }

  Map<String, Producto> get productosPorId => {
    for (final p in productos) p.id: p,
  };

  Producto? producto(String id) => _buscar(productos, (p) => p.id == id);
  Categoria? categoria(String id) => _buscar(categorias, (c) => c.id == id);
  Pedido? pedido(String id) => _buscar(pedidos, (p) => p.id == id);
  Usuario? usuarioPorId(String id) => _buscar(usuarios, (u) => u.id == id);
  AsignacionReparto? asignacion(String id) =>
      _buscar(asignaciones, (a) => a.id == id);

  T? _buscar<T>(List<T> lista, bool Function(T) prueba) {
    for (final x in lista) {
      if (prueba(x)) return x;
    }
    return null;
  }

  String nombreCategoria(String id) => categoria(id)?.nombre ?? 'Sin categoría';

  int get noLeidas => notificaciones.where((n) => !n.leida).length;

  List<Direccion> get direccionesActivas {
    final l = direcciones.where((d) => d.activa).toList();
    l.sort((a, b) => (b.principal ? 1 : 0) - (a.principal ? 1 : 0));
    return l;
  }

  Direccion? get direccionPrincipal {
    final l = direccionesActivas;
    return l.isEmpty ? null : l.first;
  }

  List<Usuario> get repartidoresActivos => usuarios
      .where((u) => u.rol == Rol.repartidor && u.estado == EstadoCuenta.activo)
      .toList();

  int get piezasEnCarrito => carrito.values.fold(0, (a, b) => a + b);

  List<Observacion> observacionesDe(String pedidoId) =>
      observaciones.where((o) => o.pedidoId == pedidoId).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));

  List<Evidencia> evidenciasDe(String pedidoId) =>
      evidencias.where((e) => e.pedidoId == pedidoId).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));

  // ----------------------------------------------------------------- sesión

  /// Splash: si ya había sesión (Firebase la recuerda), carga el perfil.
  Future<bool> restaurarSesion() async {
    final uid = auth.usuarioActualId;
    if (uid == null) return false;
    try {
      await _cargarPerfil(uid);
      return true;
    } catch (_) {
      await cerrarSesion();
      return false;
    }
  }

  Future<void> iniciarSesion(String correo, String contrasena) async {
    final uid = await auth.iniciarSesion(correo, contrasena);
    await _cargarPerfil(uid);
  }

  Future<void> registrarCliente({
    required String nombre,
    required String telefono,
    required String correo,
    required String contrasena,
  }) async {
    final uid = await auth.registrar(correo, contrasena);
    final nuevo = Usuario(
      id: uid,
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      correo: correo.trim().toLowerCase(),
      rol: Rol.cliente,
      estado: EstadoCuenta.activo,
      fechaRegistro: ahoraUtc(),
    );
    await db.guardar(Colecciones.usuarios, uid, nuevo.toMap());
    await _cargarPerfil(uid);
  }

  Future<void> _cargarPerfil(String uid) async {
    final datos = await db.leer(Colecciones.usuarios, uid);
    if (datos == null) {
      await auth.cerrarSesion();
      throw const ErrorNegocio('La cuenta no tiene perfil registrado.');
    }
    usuario = Usuario.fromMap(uid, datos);
    _cancelarSuscripciones();
    _avisadas.clear();
    _primeraCargaAvisos = true;
    // Una cuenta INACTIVA o SUSPENDIDA no carga datos: la app muestra el aviso.
    if (puedeOperar(usuario!)) _escucharDatos(usuario!);
    notifyListeners();
  }

  Future<void> cerrarSesion() async {
    _cancelarSuscripciones();
    await auth.cerrarSesion();
    usuario = null;
    usuarios = [];
    pedidos = [];
    asignaciones = [];
    direcciones = [];
    notificaciones = [];
    observaciones = [];
    evidencias = [];
    carrito = {};
    notifyListeners();
  }

  Future<String> recuperarAcceso(String correo) => auth.recuperarAcceso(correo);

  Future<void> cambiarContrasena(String actual, String nueva) async {
    final error = validarContrasena(nueva);
    if (error != null) throw ErrorNegocio(error);
    await auth.cambiarContrasena(actual, nueva);
  }

  Future<void> actualizarPerfil({
    required String nombre,
    required String telefono,
  }) async {
    final u = _yo;
    await db.actualizar(Colecciones.usuarios, u.id, {
      'nombre': nombre.trim(),
      'telefono': telefono.trim(),
    });
  }

  void _cancelarSuscripciones() {
    for (final s in _suscripciones) {
      s.cancel();
    }
    _suscripciones.clear();
  }

  /// Cada rol escucha SOLO lo que le corresponde (igual que firestore.rules).
  void _escucharDatos(Usuario u) {
    void escuchar<T>(
      String coleccion,
      T Function(String, Map<String, dynamic>) convertir,
      void Function(List<T>) asignar, {
      String? campo,
      Object? igualA,
    }) {
      _suscripciones.add(
        db
            .escuchar(coleccion, campo: campo, igualA: igualA)
            .listen(
              (docs) {
                asignar(docs.map((d) => convertir(d.id, d.datos)).toList());
                notifyListeners();
              },
              onError: (Object e) =>
                  debugPrint('Error al escuchar $coleccion: $e'),
            ),
      );
    }

    // Perfil propio: si el admin lo suspende, la app lo detecta al momento.
    _suscripciones.add(
      db.escucharDocumento(Colecciones.usuarios, u.id).listen((d) {
        if (d == null) return;
        usuario = Usuario.fromMap(u.id, d);
        notifyListeners();
      }),
    );

    escuchar(Colecciones.categorias, Categoria.fromMap, (l) => categorias = l);
    escuchar(Colecciones.productos, Producto.fromMap, (l) => productos = l);
    escuchar(
      Colecciones.notificaciones,
      Notificacion.fromMap,
      _recibirNotificaciones,
      campo: 'usuarioId',
      igualA: u.id,
    );

    void ordenarPedidos(List<Pedido> l) =>
        pedidos = l..sort((a, b) => b.fecha.compareTo(a.fecha));

    switch (u.rol) {
      case Rol.cliente:
        escuchar(Colecciones.pedidos, Pedido.fromMap, ordenarPedidos,
            campo: 'clienteId', igualA: u.id);
        escuchar(Colecciones.direcciones, Direccion.fromMap,
            (l) => direcciones = l, campo: 'usuarioId', igualA: u.id);
        _suscripciones.add(
          db.escucharDocumento(Colecciones.carritos, u.id).listen((d) {
            carrito = d == null ? {} : Carrito.fromMap(u.id, d).items;
            notifyListeners();
          }),
        );
      case Rol.repartidor:
        escuchar(Colecciones.pedidos, Pedido.fromMap, ordenarPedidos,
            campo: 'repartidorId', igualA: u.id);
        escuchar(Colecciones.asignaciones, AsignacionReparto.fromMap,
            (l) => asignaciones = l, campo: 'repartidorId', igualA: u.id);
        escuchar(Colecciones.observaciones, Observacion.fromMap,
            (l) => observaciones = l, campo: 'repartidorId', igualA: u.id);
        escuchar(Colecciones.evidencias, Evidencia.fromMap,
            (l) => evidencias = l, campo: 'repartidorId', igualA: u.id);
      case Rol.personal:
      case Rol.administrador:
        escuchar(Colecciones.pedidos, Pedido.fromMap, ordenarPedidos);
        escuchar(Colecciones.asignaciones, AsignacionReparto.fromMap,
            (l) => asignaciones = l);
        escuchar(Colecciones.observaciones, Observacion.fromMap,
            (l) => observaciones = l);
        escuchar(Colecciones.evidencias, Evidencia.fromMap,
            (l) => evidencias = l);
        if (u.rol == Rol.administrador) {
          escuchar(Colecciones.usuarios, Usuario.fromMap, (l) => usuarios = l);
        } else {
          // El personal solo necesita la lista de repartidores.
          escuchar(Colecciones.usuarios, Usuario.fromMap, (l) => usuarios = l,
              campo: 'rol', igualA: Rol.repartidor.name);
        }
    }
  }
  /// Guarda la lista y avisa en la barra del teléfono lo que llegó nuevo.
  /// Lo que ya existía al iniciar sesión no se avisa.
  void _recibirNotificaciones(List<Notificacion> lista) {
    notificaciones = lista..sort((a, b) => b.fecha.compareTo(a.fecha));
    final nuevas = notificacionesPorAvisar(lista, _avisadas);
    _avisadas.addAll(lista.map((n) => n.id));
    if (_primeraCargaAvisos) {
      _primeraCargaAvisos = false;
      return;
    }
    for (final n in nuevas) {
      avisos.mostrar(
        idAviso(n.id),
        'Expendio Dolores · ${n.tipo.etiqueta}',
        n.mensaje,
      );
    }
  }
  @override
  void dispose() {
    _cancelarSuscripciones();
    super.dispose();
  }

  // ---------------------------------------------------------------- carrito

  Future<void> _guardarCarrito(Map<String, int> nuevo) async {
    final u = _yo;
    carrito = nuevo;
    notifyListeners();
    await db.guardar(
      Colecciones.carritos,
      u.id,
      Carrito(usuarioId: u.id, items: nuevo).toMap(),
    );
  }

  Future<void> agregarAlCarritoProducto(Producto p, {int cantidad = 1}) {
    if (!puedeComprar(_yo.rol)) {
      throw const ErrorNegocio('Solo los clientes pueden comprar.');
    }
    return _guardarCarrito(agregarAlCarrito(carrito, p, cantidad: cantidad));
  }

  Future<void> cambiarCantidadCarrito(String productoId, int cantidad) =>
      _guardarCarrito(cambiarCantidad(carrito, productoId, cantidad));

  Future<void> vaciarCarrito() => _guardarCarrito({});

  /// Quita del carrito lo que ya no está disponible. Regresa los nombres.
  Future<List<String>> depurarCarrito() async {
    final r = quitarNoVendibles(carrito, productosPorId);
    if (r.quitados.isNotEmpty) await _guardarCarrito(r.items);
    return r.quitados;
  }

  // ---------------------------------------------------------------- pedidos

  Future<void> _notificar(
    String usuarioId,
    TipoNotificacion tipo,
    String mensaje, {
    String? pedidoId,
  }) async {
    final id = db.nuevoId(Colecciones.notificaciones);
    await db.guardar(
      Colecciones.notificaciones,
      id,
      Notificacion(
        id: id,
        usuarioId: usuarioId,
        tipo: tipo,
        mensaje: mensaje,
        pedidoId: pedidoId,
        fecha: ahoraUtc(),
      ).toMap(),
    );
  }

  /// Checkout. Vuelve a leer cada producto en la base de datos para usar el
  /// precio y la disponibilidad VIGENTES al confirmar.
  Future<Pedido> confirmarPedido({
    required TipoEntrega tipo,
    Direccion? direccion,
  }) async {
    final u = _yo;
    if (!puedeComprar(u.rol)) {
      throw const ErrorNegocio('Solo los clientes pueden hacer pedidos.');
    }
    if (tipo == TipoEntrega.domicilio && direccion == null) {
      throw const ErrorNegocio('Selecciona una dirección de entrega.');
    }
    final vigentes = <String, Producto>{};
    for (final id in carrito.keys) {
      final d = await db.leer(Colecciones.productos, id);
      if (d != null) vigentes[id] = Producto.fromMap(id, d);
    }
    final detalles = detallesDesdeCarrito(carrito, vigentes);
    final subtotal = calcularSubtotal(detalles);
    final ahora = ahoraUtc();
    final id = db.nuevoId(Colecciones.pedidos);
    final folio = formatearFolio(
      await db.siguienteConsecutivo(Colecciones.pedidos),
    );
    final esDomicilio = tipo == TipoEntrega.domicilio;
    final nuevo = Pedido(
      id: id,
      folio: folio,
      clienteId: u.id,
      clienteNombre: u.nombre,
      clienteTelefono: u.telefono,
      fecha: ahora,
      tipoEntrega: tipo,
      direccionId: esDomicilio ? direccion!.id : null,
      direccionCopia: esDomicilio ? direccion!.textoCompleto : null,
      latitud: esDomicilio ? direccion!.latitud : null,
      longitud: esDomicilio ? direccion!.longitud : null,
      detalles: detalles,
      costoEnvio: calcularCostoEnvio(tipo, subtotal),
      estado: EstadoPedido.pendiente,
      historial: [
        HistorialEstado(
          estadoAnterior: null,
          estadoNuevo: EstadoPedido.pendiente,
          fecha: ahora,
          usuarioId: u.id,
          comentario: 'Pedido registrado',
        ),
      ],
    );
    await db.guardar(Colecciones.pedidos, id, nuevo.toMap());
    await vaciarCarrito();
    await _notificar(
      u.id,
      TipoNotificacion.pedido,
      'Tu pedido $folio se registró. Total ${formatearDinero(nuevo.total)}.',
      pedidoId: id,
    );
    return nuevo;
  }

  Future<void> _aplicarEstado(
    Pedido p,
    EstadoPedido nuevo,
    String comentario, {
    Map<String, dynamic> extra = const {},
  }) async {
    final u = _yo;
    final h = registrarCambio(p, nuevo, u.id, comentario, ahoraUtc());
    await db.actualizar(Colecciones.pedidos, p.id, {
      'estado': nuevo.name,
      'historial': [...p.historial, h].map((x) => x.toMap()).toList(),
      ...extra,
    });
    if (p.clienteId != u.id) {
      await _notificar(
        p.clienteId,
        TipoNotificacion.pedido,
        'Tu pedido ${p.folio} ahora está: ${nuevo.etiqueta}.'
        '${h.comentario.isEmpty ? '' : ' ${h.comentario}'}',
        pedidoId: p.id,
      );
    }
  }

  /// Cambio manual desde la administración de pedidos (con comentario).
  Future<void> cambiarEstadoPedido(
    Pedido p,
    EstadoPedido nuevo,
    String comentario,
  ) async {
    final u = _yo;
    if (!estadosManualesPermitidos(p, u.rol).contains(nuevo)) {
      throw const ErrorNegocio('No tienes permiso para ese cambio.');
    }
    if (comentario.trim().isEmpty) {
      throw const ErrorNegocio('Escribe un comentario para el historial.');
    }
    if (nuevo == EstadoPedido.cancelado) return cancelarPedido(p, comentario);
    await _aplicarEstado(p, nuevo, comentario);
  }

  Future<void> cancelarPedido(Pedido p, String motivo) async {
    final u = _yo;
    if (!puedeCancelar(p, u.rol)) {
      throw const ErrorNegocio('Este pedido ya no se puede cancelar.');
    }
    final asig = asignacionVigente(p.id, asignaciones);
    await _aplicarEstado(
      p,
      EstadoPedido.cancelado,
      motivo.trim().isEmpty ? 'Cancelado' : motivo,
      extra: {'repartidorId': null},
    );
    if (asig != null) {
      await db.actualizar(Colecciones.asignaciones, asig.id, {
        'estado': EstadoAsignacion.cancelada.name,
        'comentarioCierre': 'Pedido cancelado',
      });
    }
  }

  // ------------------------------------------------------------- asignación

  Future<void> asignarRepartidor({
    required Pedido pedido,
    required Usuario repartidor,
    required DateTime fechaEntrega,
    String observaciones = '',
  }) async {
    final u = _yo;
    if (!puedeAsignarReparto(u.rol)) {
      throw const ErrorNegocio('Sin permiso para asignar repartos.');
    }
    if (!pedidosPorAsignar([pedido], asignaciones).contains(pedido)) {
      throw const ErrorNegocio('Este pedido no se puede asignar.');
    }
    final id = db.nuevoId(Colecciones.asignaciones);
    final a = AsignacionReparto(
      id: id,
      pedidoId: pedido.id,
      folio: pedido.folio,
      repartidorId: repartidor.id,
      repartidorNombre: repartidor.nombre,
      fechaAsignacion: ahoraUtc(),
      fechaEntrega: fechaEntrega.toUtc(),
      observaciones: observaciones.trim(),
      estado: EstadoAsignacion.asignada,
    );
    await db.guardar(Colecciones.asignaciones, id, a.toMap());
    await db.actualizar(Colecciones.pedidos, pedido.id, {
      'repartidorId': repartidor.id,
    });
    await _notificar(
      repartidor.id,
      TipoNotificacion.entrega,
      'Se te asignó el pedido ${pedido.folio}.',
      pedidoId: pedido.id,
    );
  }

  Future<void> cambiarAsignacion({
    required AsignacionReparto asignacion,
    required Usuario repartidor,
    required DateTime fechaEntrega,
    String observaciones = '',
  }) async {
    final u = _yo;
    if (!puedeAsignarReparto(u.rol) || !puedeModificarAsignacion(asignacion)) {
      throw const ErrorNegocio('Esta asignación ya no se puede cambiar.');
    }
    await db.actualizar(Colecciones.asignaciones, asignacion.id, {
      'repartidorId': repartidor.id,
      'repartidorNombre': repartidor.nombre,
      'fechaEntrega': fechaEntrega.toUtc().millisecondsSinceEpoch,
      'observaciones': observaciones.trim(),
    });
    await db.actualizar(Colecciones.pedidos, asignacion.pedidoId, {
      'repartidorId': repartidor.id,
    });
    if (repartidor.id != asignacion.repartidorId) {
      await _notificar(
        repartidor.id,
        TipoNotificacion.entrega,
        'Se te asignó el pedido ${asignacion.folio}.',
        pedidoId: asignacion.pedidoId,
      );
    }
  }

  Future<void> cancelarAsignacion(
    AsignacionReparto asignacion,
    String motivo,
  ) async {
    final u = _yo;
    if (!puedeAsignarReparto(u.rol) || !puedeModificarAsignacion(asignacion)) {
      throw const ErrorNegocio('Esta asignación ya no se puede cancelar.');
    }
    await db.actualizar(Colecciones.asignaciones, asignacion.id, {
      'estado': EstadoAsignacion.cancelada.name,
      'comentarioCierre': motivo.trim(),
    });
    await db.actualizar(Colecciones.pedidos, asignacion.pedidoId, {
      'repartidorId': null,
    });
  }

  // --------------------------------------------------------------- entregas

  Future<void> iniciarEntrega(AsignacionReparto a) async {
    final u = _yo;
    final p = pedido(a.pedidoId);
    if (p == null || a.repartidorId != u.id || !puedeIniciarEntrega(a, p)) {
      throw const ErrorNegocio(
        'Solo puedes iniciar entregas asignadas a ti con el pedido LISTO.',
      );
    }
    await db.actualizar(Colecciones.asignaciones, a.id, {
      'estado': EstadoAsignacion.enCamino.name,
      'horaSalida': ahoraUtc().millisecondsSinceEpoch,
    });
    await _aplicarEstado(p, EstadoPedido.enCamino, 'Salió a reparto');
  }

  Future<void> cerrarEntrega({
    required AsignacionReparto asignacion,
    required ResultadoEntrega resultado,
    required DateTime horaEntrega,
    String comentario = '',
  }) async {
    final u = _yo;
    final p = pedido(asignacion.pedidoId);
    if (p == null ||
        asignacion.repartidorId != u.id ||
        !puedeCerrarEntrega(asignacion)) {
      throw const ErrorNegocio('Esta entrega no está en camino.');
    }
    final errorHora = validarHoraEntrega(
      asignacion.horaSalida,
      horaEntrega,
      ahoraUtc(),
    );
    if (errorHora != null) throw ErrorNegocio(errorHora);
    if (resultadoRequiereObservacion(resultado) &&
        comentario.trim().isEmpty &&
        observacionesDe(p.id).isEmpty) {
      throw const ErrorNegocio(
        'Explica qué pasó: escribe una observación para este resultado.',
      );
    }
    await db.actualizar(Colecciones.asignaciones, asignacion.id, {
      'estado': EstadoAsignacion.finalizada.name,
      'horaEntrega': horaEntrega.toUtc().millisecondsSinceEpoch,
      'resultado': resultado.name,
      'comentarioCierre': comentario.trim(),
    });
    await _aplicarEstado(
      p,
      estadoPedidoPorResultado(resultado),
      'Entrega: ${resultado.etiqueta}. ${comentario.trim()}',
    );
  }

  Future<void> registrarObservacion({
    required AsignacionReparto asignacion,
    required TipoObservacion tipo,
    required String descripcion,
    Uint8List? foto,
    String? nombreFoto,
  }) async {
    final u = _yo;
    if (asignacion.repartidorId != u.id) {
      throw const ErrorNegocio('Esta entrega no es tuya.');
    }
    if (descripcion.trim().isEmpty) {
      throw const ErrorNegocio('Escribe la descripción.');
    }
    if (foto != null) {
      final error = validarArchivoEvidencia(nombreFoto ?? 'foto.jpg', foto.length);
      if (error != null) throw ErrorNegocio(error);
    }
    final id = db.nuevoId(Colecciones.observaciones);
    await db.guardar(
      Colecciones.observaciones,
      id,
      Observacion(
        id: id,
        pedidoId: asignacion.pedidoId,
        asignacionId: asignacion.id,
        repartidorId: u.id,
        tipo: tipo,
        descripcion: descripcion.trim(),
        fotoBase64: foto == null ? null : base64Encode(foto),
        fecha: ahoraUtc(), // la fecha la registra la app, no el usuario
      ).toMap(),
    );
  }

  Future<void> registrarEvidencia({
    required AsignacionReparto asignacion,
    required String nombreArchivo,
    required Uint8List bytes,
    required String descripcion,
    required bool consentimiento,
  }) async {
    final u = _yo;
    if (asignacion.repartidorId != u.id) {
      throw const ErrorNegocio('Esta entrega no es tuya.');
    }
    final error = validarArchivoEvidencia(nombreArchivo, bytes.length);
    if (error != null) throw ErrorNegocio(error);
    if (descripcion.trim().isEmpty) {
      throw const ErrorNegocio('Describe la evidencia.');
    }
    final id = db.nuevoId(Colecciones.evidencias);
    await db.guardar(
      Colecciones.evidencias,
      id,
      Evidencia(
        id: id,
        pedidoId: asignacion.pedidoId,
        asignacionId: asignacion.id,
        repartidorId: u.id,
        formato: extensionDe(nombreArchivo),
        tamanoBytes: bytes.length,
        descripcion: descripcion.trim(),
        archivoBase64: base64Encode(bytes),
        consentimiento: consentimiento,
        fecha: ahoraUtc(),
      ).toMap(),
    );
  }

  // --------------------------------------------------------------- catálogo

  void _exigirCatalogo() {
    if (!puedeGestionarCatalogo(_yo.rol)) {
      throw const ErrorNegocio('Sin permiso para modificar el catálogo.');
    }
  }

  Future<void> guardarProducto(Producto p) async {
    _exigirCatalogo();
    final id = p.id.isEmpty ? db.nuevoId(Colecciones.productos) : p.id;
    await db.guardar(Colecciones.productos, id, p.toMap());
  }

  /// Baja lógica (o reactivación).
  Future<void> cambiarActivoProducto(Producto p) async {
    _exigirCatalogo();
    await db.actualizar(Colecciones.productos, p.id, {'activo': !p.activo});
  }

  Future<void> guardarCategoria(Categoria c) async {
    _exigirCatalogo();
    final id = c.id.isEmpty ? db.nuevoId(Colecciones.categorias) : c.id;
    await db.guardar(Colecciones.categorias, id, c.toMap());
  }

  Future<void> cambiarActivaCategoria(Categoria c) async {
    _exigirCatalogo();
    await db.actualizar(Colecciones.categorias, c.id, {'activa': !c.activa});
  }

  bool categoriaTieneProductos(String id) =>
      productos.any((p) => p.categoriaId == id);

  Future<void> eliminarCategoria(Categoria c) async {
    _exigirCatalogo();
    if (categoriaTieneProductos(c.id)) {
      throw const ErrorNegocio(
        'La categoría tiene productos asociados. Desactívala en su lugar.',
      );
    }
    await db.eliminar(Colecciones.categorias, c.id);
  }

  Future<void> cargarCatalogoDeEjemplo() async {
    if (_yo.rol != Rol.administrador) {
      throw const ErrorNegocio('Solo el administrador.');
    }
    await cargarCatalogoEjemplo(db);
  }

  // ------------------------------------------------------------- direcciones

  Future<void> guardarDireccion(Direccion d) async {
    final u = _yo;
    final id = d.id.isEmpty ? db.nuevoId(Colecciones.direcciones) : d.id;
    // La primera dirección se vuelve la principal.
    final principal = d.principal || direccionesActivas.every((x) => x.id == id);
    if (principal) {
      for (final otra in direccionesActivas.where(
        (x) => x.principal && x.id != id,
      )) {
        await db.actualizar(Colecciones.direcciones, otra.id, {
          'principal': false,
        });
      }
    }
    final datos = d.toMap()
      ..['usuarioId'] = u.id
      ..['principal'] = principal;
    await db.guardar(Colecciones.direcciones, id, datos);
  }

  /// Si la dirección se usó en pedidos se hace baja lógica; si no, se borra.
  Future<void> eliminarDireccion(Direccion d) async {
    _yo;
    final usada = pedidos.any((p) => p.direccionId == d.id);
    if (usada) {
      await db.actualizar(Colecciones.direcciones, d.id, {
        'activa': false,
        'principal': false,
      });
    } else {
      await db.eliminar(Colecciones.direcciones, d.id);
    }
    if (d.principal) {
      final resto = direccionesActivas.where((x) => x.id != d.id);
      if (resto.isNotEmpty) {
        await db.actualizar(Colecciones.direcciones, resto.first.id, {
          'principal': true,
        });
      }
    }
  }

  // ---------------------------------------------------------- notificaciones

  Future<void> marcarLeida(Notificacion n) async {
    if (n.leida) return;
    await db.actualizar(Colecciones.notificaciones, n.id, {'leida': true});
  }

  Future<void> marcarTodasLeidas() async {
    for (final n in notificaciones.where((n) => !n.leida)) {
      await marcarLeida(n);
    }
  }

  // ---------------------------------------------------------------- usuarios

  void _exigirAdmin() {
    if (!puedeAdministrarUsuarios(_yo.rol)) {
      throw const ErrorNegocio('Solo el administrador gestiona usuarios.');
    }
  }

  Future<void> crearUsuario({
    required String nombre,
    required String telefono,
    required String correo,
    required Rol rol,
    required EstadoCuenta estado,
    required String contrasena,
  }) async {
    _exigirAdmin();
    final uid = await auth.crearCuentaComoAdmin(correo, contrasena);
    await db.guardar(
      Colecciones.usuarios,
      uid,
      Usuario(
        id: uid,
        nombre: nombre.trim(),
        telefono: telefono.trim(),
        correo: correo.trim().toLowerCase(),
        rol: rol,
        estado: estado,
        fechaRegistro: ahoraUtc(),
      ).toMap(),
    );
  }

  /// El correo no se cambia aquí porque es el usuario de inicio de sesión.
  Future<void> actualizarUsuario(Usuario u) async {
    _exigirAdmin();
    if (u.id == usuario!.id &&
        (u.rol != Rol.administrador || u.estado != EstadoCuenta.activo)) {
      throw const ErrorNegocio(
        'No puedes quitarte el rol de administrador ni suspender tu cuenta.',
      );
    }
    await db.actualizar(Colecciones.usuarios, u.id, {
      'nombre': u.nombre.trim(),
      'telefono': u.telefono.trim(),
      'rol': u.rol.name,
      'estado': u.estado.name,
    });
  }
}
