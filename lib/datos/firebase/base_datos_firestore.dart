import 'package:cloud_firestore/cloud_firestore.dart';

import '../base_datos.dart';

/// Implementación con Cloud Firestore (plan gratuito Spark).
/// Las reglas de seguridad están en firestore.rules (raíz del proyecto).
class BaseDatosFirestore implements BaseDatos {
  final FirebaseFirestore _db;
  BaseDatosFirestore([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  @override
  Stream<List<Documento>> escuchar(
    String coleccion, {
    String? campo,
    Object? igualA,
  }) {
    Query<Map<String, dynamic>> consulta = _db.collection(coleccion);
    if (campo != null) consulta = consulta.where(campo, isEqualTo: igualA);
    return consulta.snapshots().map(
      (s) => s.docs.map((d) => Documento(d.id, d.data())).toList(),
    );
  }

  @override
  Stream<Map<String, dynamic>?> escucharDocumento(String coleccion, String id) =>
      _db.collection(coleccion).doc(id).snapshots().map((d) => d.data());

  @override
  Future<Map<String, dynamic>?> leer(String coleccion, String id) async =>
      (await _db.collection(coleccion).doc(id).get()).data();

  @override
  Future<void> guardar(
    String coleccion,
    String id,
    Map<String, dynamic> datos,
  ) => _db.collection(coleccion).doc(id).set(datos);

  @override
  Future<void> actualizar(
    String coleccion,
    String id,
    Map<String, dynamic> campos,
  ) => _db.collection(coleccion).doc(id).update(campos);

  @override
  Future<void> eliminar(String coleccion, String id) =>
      _db.collection(coleccion).doc(id).delete();

  @override
  String nuevoId(String coleccion) => _db.collection(coleccion).doc().id;

  @override
  Future<int> siguienteConsecutivo(String contador) {
    final ref = _db.collection(Colecciones.contadores).doc(contador);
    return _db.runTransaction<int>((tx) async {
      final snap = await tx.get(ref);
      final siguiente = ((snap.data()?['valor'] as num?)?.toInt() ?? 0) + 1;
      tx.set(ref, {'valor': siguiente});
      return siguiente;
    });
  }
}
