import 'dart:async';
import 'dart:convert';

import '../base_datos.dart';

/// Base de datos en memoria para el modo demo. Se pierde al cerrar la app.
class BaseDatosMemoria implements BaseDatos {
  final _datos = <String, Map<String, Map<String, dynamic>>>{};
  final _cambios = StreamController<String>.broadcast();
  final _contadores = <String, int>{};
  int _siguienteId = 1;

  // Copia profunda para que nadie modifique los datos "guardados" por fuera.
  Map<String, dynamic> _copia(Map<String, dynamic> m) =>
      Map<String, dynamic>.from(jsonDecode(jsonEncode(m)) as Map);

  Map<String, Map<String, dynamic>> _col(String c) =>
      _datos.putIfAbsent(c, () => {});

  List<Documento> _consultar(String c, String? campo, Object? igualA) => _col(c)
      .entries
      .where((e) => campo == null || e.value[campo] == igualA)
      .map((e) => Documento(e.key, _copia(e.value)))
      .toList();

  @override
  Stream<List<Documento>> escuchar(
    String coleccion, {
    String? campo,
    Object? igualA,
  }) async* {
    yield _consultar(coleccion, campo, igualA);
    await for (final c in _cambios.stream) {
      if (c == coleccion) yield _consultar(coleccion, campo, igualA);
    }
  }

  @override
  Stream<Map<String, dynamic>?> escucharDocumento(
    String coleccion,
    String id,
  ) async* {
    yield await leer(coleccion, id);
    await for (final c in _cambios.stream) {
      if (c == coleccion) yield await leer(coleccion, id);
    }
  }

  @override
  Future<Map<String, dynamic>?> leer(String coleccion, String id) async {
    final d = _col(coleccion)[id];
    return d == null ? null : _copia(d);
  }

  @override
  Future<void> guardar(
    String coleccion,
    String id,
    Map<String, dynamic> datos,
  ) async {
    _col(coleccion)[id] = _copia(datos);
    _cambios.add(coleccion);
  }

  @override
  Future<void> actualizar(
    String coleccion,
    String id,
    Map<String, dynamic> campos,
  ) async {
    final actual = _col(coleccion)[id];
    if (actual == null) throw StateError('No existe $coleccion/$id');
    actual.addAll(_copia(campos));
    _cambios.add(coleccion);
  }

  @override
  Future<void> eliminar(String coleccion, String id) async {
    _col(coleccion).remove(id);
    _cambios.add(coleccion);
  }

  @override
  String nuevoId(String coleccion) => '$coleccion-${_siguienteId++}';

  @override
  Future<int> siguienteConsecutivo(String contador) async =>
      _contadores[contador] = (_contadores[contador] ?? 0) + 1;
}
