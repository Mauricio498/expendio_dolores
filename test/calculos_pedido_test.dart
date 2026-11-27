import 'package:expendio_dolores/logica/calculos_pedido.dart';
import 'package:expendio_dolores/modelos/enums.dart';
import 'package:expendio_dolores/modelos/pedido.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const detalles = [
    DetallePedido(
      productoId: 'p1',
      nombre: 'Pan blanco',
      precioUnitario: 36,
      cantidad: 2,
    ),
    DetallePedido(
      productoId: 'p2',
      nombre: 'Mantecadas',
      precioUnitario: 20.5,
      cantidad: 3,
    ),
  ];

  group('Cálculos del pedido', () {
    test('importe = precio × cantidad', () {
      expect(calcularImporte(20.5, 3), 61.5);
      expect(calcularImporte(0.1, 3), 0.3);
    });

    test('subtotal suma los importes', () {
      expect(calcularSubtotal(detalles), 133.5);
      expect(calcularSubtotal(const []), 0);
    });

    test('recoger en establecimiento no cobra envío', () {
      expect(calcularCostoEnvio(TipoEntrega.recogidaEstablecimiento, 50), 0);
    });

    test('a domicilio cobra envío bajo el mínimo', () {
      expect(
        calcularCostoEnvio(TipoEntrega.domicilio, 133.5),
        costoEnvioDomicilio,
      );
    });

    test('a domicilio es gratis desde el mínimo', () {
      expect(calcularCostoEnvio(TipoEntrega.domicilio, envioGratisDesde), 0);
    });

    test('total = subtotal + envío', () {
      expect(calcularTotal(133.5, 15), 148.5);
    });

    test('folio con 5 dígitos', () {
      expect(formatearFolio(7), 'PED-00007');
      expect(formatearFolio(12345), 'PED-12345');
    });

    test('formato de dinero', () {
      expect(formatearDinero(5), '\$5.00');
    });
  });
}
