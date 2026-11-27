import 'dart:convert';

import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/catalogo.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/imagenes.dart';

/// Crear / editar / desactivar producto (Personal o Administrador).
class ProductoFormularioPantalla extends StatefulWidget {
  final Producto? producto;
  const ProductoFormularioPantalla({super.key, this.producto});

  @override
  State<ProductoFormularioPantalla> createState() =>
      _ProductoFormularioPantallaState();
}

class _ProductoFormularioPantallaState
    extends State<ProductoFormularioPantalla> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.producto?.nombre);
  late final _descripcion = TextEditingController(
    text: widget.producto?.descripcion,
  );
  late final _presentacion = TextEditingController(
    text: widget.producto?.presentacion ?? 'Paquete',
  );
  late final _precio = TextEditingController(
    text: widget.producto?.precio.toStringAsFixed(2),
  );
  late String? _categoriaId = widget.producto?.categoriaId;
  late bool _disponible = widget.producto?.disponible ?? true;
  late String? _imagen = widget.producto?.imagenBase64;
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _presentacion.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _elegirImagen() async {
    // Imagen pequeña: 600 px y calidad 55 (~40-80 KB).
    final img = await elegirImagen(context, anchoMaximo: 600, calidad: 55);
    if (img == null || !mounted) return;
    final error = validarArchivoEvidencia(img.nombre, img.bytes.length);
    if (error != null) {
      mostrarMensaje(context, error, error: true);
      return;
    }
    setState(() => _imagen = base64Encode(img.bytes));
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final e = EstadoScope.leer(context);
    final p = Producto(
      id: widget.producto?.id ?? '',
      categoriaId: _categoriaId!,
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      presentacion: _presentacion.text.trim(),
      precio: double.parse(_precio.text.trim()),
      imagenBase64: _imagen,
      disponible: _disponible,
      activo: widget.producto?.activo ?? true,
    );
    setState(() => _guardando = true);
    final ok = await ejecutar(
      context,
      () => e.guardarProducto(p),
      exito: 'Producto guardado.',
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final categorias = e.categorias
        .where((c) => c.activa || c.id == _categoriaId)
        .toList();
    final editando = widget.producto != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar producto' : 'Nuevo producto')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            GestureDetector(
              onTap: _elegirImagen,
              child: Stack(
                children: [
                  ImagenBase64(_imagen, alto: 170, radio: 16),
                  const Positioned(
                    right: 10,
                    bottom: 10,
                    child: CircleAvatar(child: Icon(Icons.photo_camera)),
                  ),
                ],
              ),
            ),
            if (_imagen != null)
              TextButton(
                onPressed: () => setState(() => _imagen = null),
                child: const Text('Quitar imagen'),
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoriaId,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final c in categorias)
                  DropdownMenuItem(value: c.id, child: Text(c.nombre)),
              ],
              onChanged: (v) => setState(() => _categoriaId = v),
              validator: (v) => v == null ? 'Elige una categoría' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) => validarRequerido(v, 'El nombre'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descripcion,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Descripción'),
              validator: (v) => validarRequerido(v, 'La descripción'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _presentacion,
              decoration: const InputDecoration(labelText: 'Presentación'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _precio,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Precio', prefixText: '\$ '),
              validator: validarPrecio,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Disponible para venta'),
              subtitle: const Text('Si no hay existencia, apágalo.'),
              value: _disponible,
              onChanged: (v) => setState(() => _disponible = v),
            ),
            const SizedBox(height: 12),
            BotonPrincipal(
              texto: 'Guardar producto',
              icono: Icons.save_outlined,
              cargando: _guardando,
              onPressed: _guardar,
            ),
            if (editando) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final p = widget.producto!;
                  final ok = await ejecutar(
                    context,
                    () => e.cambiarActivoProducto(p),
                    exito: p.activo ? 'Producto desactivado.' : 'Producto reactivado.',
                  );
                  if (ok && context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.visibility_off_outlined),
                label: Text(
                  widget.producto!.activo
                      ? 'Desactivar (se conserva en el historial)'
                      : 'Reactivar producto',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
