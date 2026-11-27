/// Error de una regla del negocio (por ejemplo, agregar un producto no
/// disponible). Las pantallas muestran [mensaje] al usuario.
class ErrorNegocio implements Exception {
  final String mensaje;
  const ErrorNegocio(this.mensaje);

  @override
  String toString() => mensaje;
}
