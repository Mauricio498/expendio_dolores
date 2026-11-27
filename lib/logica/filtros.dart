import '../modelos/catalogo.dart';
import '../modelos/enums.dart';
import '../modelos/pedido.dart';
import '../modelos/usuario.dart';
import 'fechas.dart';

String _normalizar(String texto) => texto
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .trim();

/// Búsqueda por texto (sin importar acentos), categoría y disponibilidad.
/// Los productos dados de baja solo aparecen si [incluirInactivos].
List<Producto> filtrarProductos(
  Iterable<Producto> productos, {
  String texto = '',
  String? categoriaId,
  bool soloDisponibles = false,
  bool incluirInactivos = false,
}) {
  final t = _normalizar(texto);
  return productos.where((p) {
    if (!incluirInactivos && !p.activo) return false;
    if (categoriaId != null && p.categoriaId != categoriaId) return false;
    if (soloDisponibles && !p.disponible) return false;
    if (t.isEmpty) return true;
    return _normalizar(p.nombre).contains(t) ||
        _normalizar(p.descripcion).contains(t);
  }).toList();
}

/// Filtra por estado y por día (hora local). Ordena del más reciente al
/// más antiguo.
List<Pedido> filtrarPedidos(
  Iterable<Pedido> pedidos, {
  EstadoPedido? estado,
  DateTime? dia,
}) {
  final lista = pedidos.where((p) {
    if (estado != null && p.estado != estado) return false;
    if (dia != null && !mismoDiaLocal(p.fecha, dia)) return false;
    return true;
  }).toList();
  lista.sort((a, b) => b.fecha.compareTo(a.fecha));
  return lista;
}

List<Usuario> filtrarUsuarios(
  Iterable<Usuario> usuarios, {
  String texto = '',
  Rol? rol,
}) {
  final t = _normalizar(texto);
  return usuarios.where((u) {
    if (rol != null && u.rol != rol) return false;
    if (t.isEmpty) return true;
    return _normalizar(u.nombre).contains(t) ||
        _normalizar(u.correo).contains(t) ||
        u.telefono.contains(t);
  }).toList();
}
