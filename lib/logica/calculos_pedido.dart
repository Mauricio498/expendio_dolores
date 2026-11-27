import '../modelos/enums.dart';
import '../modelos/pedido.dart';

// Fórmula única para importes, subtotal, envío y total.
// Toda la app (carrito, checkout, detalle, reportes) usa estas funciones.

/// Costo fijo de envío a domicilio dentro de la zona de reparto.
const double costoEnvioDomicilio = 15;

/// A partir de este subtotal el envío a domicilio es gratis.
const double envioGratisDesde = 300;

double redondear(double valor) => (valor * 100).roundToDouble() / 100;

/// importe = precioUnitario × cantidad
double calcularImporte(double precioUnitario, int cantidad) =>
    redondear(precioUnitario * cantidad);

/// subtotal = Σ importes
double calcularSubtotal(Iterable<DetallePedido> detalles) =>
    redondear(detalles.fold<double>(0, (suma, d) => suma + d.importe));

/// Recoger en el establecimiento no cobra envío. A domicilio cobra
/// [costoEnvioDomicilio] salvo que el subtotal llegue a [envioGratisDesde].
double calcularCostoEnvio(TipoEntrega tipo, double subtotal) {
  if (tipo == TipoEntrega.recogidaEstablecimiento) return 0;
  if (subtotal >= envioGratisDesde) return 0;
  return costoEnvioDomicilio;
}

/// total = subtotal + envío
double calcularTotal(double subtotal, double costoEnvio) =>
    redondear(subtotal + costoEnvio);

/// PED-00001, PED-00002, ...
String formatearFolio(int consecutivo) =>
    'PED-${consecutivo.toString().padLeft(5, '0')}';

String formatearDinero(double valor) => '\$${valor.toStringAsFixed(2)}';
