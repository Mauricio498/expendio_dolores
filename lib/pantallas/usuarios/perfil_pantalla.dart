import 'package:flutter/material.dart';

import '../../datos/datos_ejemplo.dart';
import '../../logica/validaciones.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../principal/principal_pantalla.dart';

/// Perfil propio: editar nombre y teléfono, cambiar contraseña y cerrar
/// sesión. El correo, rol y estado solo los cambia el administrador.
class PerfilPantalla extends StatefulWidget {
  final bool enPestana;
  const PerfilPantalla({super.key, this.enPestana = false});

  @override
  State<PerfilPantalla> createState() => _PerfilPantallaState();
}

class _PerfilPantallaState extends State<PerfilPantalla> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  bool _cargado = false;

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _cambiarContrasena() async {
    final actual = TextEditingController();
    final nueva = TextEditingController();
    final llave = GlobalKey<FormState>();
    final e = EstadoScope.leer(context);
    final enviar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Form(
          key: llave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: actual,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Contraseña actual'),
                validator: (v) => validarRequerido(v, 'La contraseña actual'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nueva,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Nueva contraseña'),
                validator: validarContrasena,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (llave.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
    if (enviar == true && mounted) {
      await ejecutar(
        context,
        () => e.cambiarContrasena(actual.text, nueva.text),
        exito: 'Contraseña actualizada.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final u = e.usuario;
    if (u == null) return const SizedBox.shrink();
    if (!_cargado) {
      _cargado = true;
      _nombre.text = u.nombre;
      _telefono.text = u.telefono;
    }

    final cuerpo = Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: azul,
              child: Text(
                u.nombre.isEmpty ? '?' : u.nombre[0].toUpperCase(),
                style: const TextStyle(fontSize: 30, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              '${u.rol.etiqueta} · ${u.estado.etiqueta}',
              style: const TextStyle(color: gris),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nombre,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) => validarRequerido(v, 'El nombre'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _telefono,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Teléfono'),
            validator: validarTelefono,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: u.correo,
            enabled: false,
            decoration: const InputDecoration(labelText: 'Correo'),
          ),
          const SizedBox(height: 16),
          BotonPrincipal(
            texto: 'Guardar datos',
            icono: Icons.save_outlined,
            onPressed: () {
              if (!_form.currentState!.validate()) return;
              ejecutar(
                context,
                () => e.actualizarPerfil(nombre: _nombre.text, telefono: _telefono.text),
                exito: 'Datos actualizados.',
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _cambiarContrasena,
            icon: const Icon(Icons.password),
            label: const Text('Cambiar contraseña'),
          ),
          if (u.rol == Rol.administrador) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                if (await confirmar(
                      context,
                      'Catálogo de ejemplo',
                      'Se agregarán (o reemplazarán) ${productosEjemplo.length} '
                          'productos y ${categoriasEjemplo.length} categorías de ejemplo.',
                    ) &&
                    context.mounted) {
                  await ejecutar(context, e.cargarCatalogoDeEjemplo,
                      exito: 'Catálogo de ejemplo cargado.');
                }
              },
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Cargar catálogo de ejemplo'),
            ),
          ],
          const SizedBox(height: 20),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => salirDeLaCuenta(context),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    return widget.enPestana
        ? cuerpo
        : Scaffold(appBar: AppBar(title: const Text('Mi perfil')), body: cuerpo);
  }
}
