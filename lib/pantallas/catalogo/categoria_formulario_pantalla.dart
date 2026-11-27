import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/catalogo.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';

class CategoriaFormularioPantalla extends StatefulWidget {
  final Categoria? categoria;
  const CategoriaFormularioPantalla({super.key, this.categoria});

  @override
  State<CategoriaFormularioPantalla> createState() =>
      _CategoriaFormularioPantallaState();
}

class _CategoriaFormularioPantallaState
    extends State<CategoriaFormularioPantalla> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.categoria?.nombre);
  late final _descripcion = TextEditingController(
    text: widget.categoria?.descripcion,
  );
  late bool _activa = widget.categoria?.activa ?? true;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final e = EstadoScope.leer(context);
    final repetida = e.categorias.any(
      (c) =>
          c.id != widget.categoria?.id &&
          c.nombre.toLowerCase() == _nombre.text.trim().toLowerCase(),
    );
    if (repetida) {
      mostrarMensaje(context, 'Ya existe una categoría con ese nombre.', error: true);
      return;
    }
    final ok = await ejecutar(
      context,
      () => e.guardarCategoria(
        Categoria(
          id: widget.categoria?.id ?? '',
          nombre: _nombre.text.trim(),
          descripcion: _descripcion.text.trim(),
          activa: _activa,
        ),
      ),
      exito: 'Categoría guardada.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.categoria == null ? 'Nueva categoría' : 'Editar categoría'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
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
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Activa'),
            subtitle: const Text('Las inactivas no aparecen en el catálogo.'),
            value: _activa,
            onChanged: (v) => setState(() => _activa = v),
          ),
          const SizedBox(height: 12),
          BotonPrincipal(
            texto: 'Guardar categoría',
            icono: Icons.save_outlined,
            onPressed: _guardar,
          ),
        ],
      ),
    ),
  );
}
