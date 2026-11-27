import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../modelos/enums.dart';
import '../../modelos/usuario.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';

/// Nombre, teléfono, correo, rol y estado. La contraseña solo se captura al
/// crear la cuenta y nunca se muestra.
class UsuarioFormularioPantalla extends StatefulWidget {
  final Usuario? usuario;
  const UsuarioFormularioPantalla({super.key, this.usuario});

  @override
  State<UsuarioFormularioPantalla> createState() =>
      _UsuarioFormularioPantallaState();
}

class _UsuarioFormularioPantallaState extends State<UsuarioFormularioPantalla> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.usuario?.nombre);
  late final _telefono = TextEditingController(text: widget.usuario?.telefono);
  late final _correo = TextEditingController(text: widget.usuario?.correo);
  final _contrasena = TextEditingController();
  late Rol _rol = widget.usuario?.rol ?? Rol.repartidor;
  late EstadoCuenta _estado = widget.usuario?.estado ?? EstadoCuenta.activo;
  bool _guardando = false;

  bool get _nuevo => widget.usuario == null;

  @override
  void dispose() {
    for (final c in [_nombre, _telefono, _correo, _contrasena]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final e = EstadoScope.leer(context);
    setState(() => _guardando = true);
    final ok = await ejecutar(
      context,
      () => _nuevo
          ? e.crearUsuario(
              nombre: _nombre.text,
              telefono: _telefono.text,
              correo: _correo.text,
              rol: _rol,
              estado: _estado,
              contrasena: _contrasena.text,
            )
          : e.actualizarUsuario(
              widget.usuario!.copyWith(
                nombre: _nombre.text,
                telefono: _telefono.text,
                rol: _rol,
                estado: _estado,
              ),
            ),
      exito: _nuevo ? 'Cuenta creada.' : 'Usuario actualizado.',
    );
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> _restablecer() async {
    final e = EstadoScope.leer(context);
    await ejecutar(context, () async {
      final msg = await e.recuperarAcceso(widget.usuario!.correo);
      if (mounted) mostrarMensaje(context, msg);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_nuevo ? 'Nuevo usuario' : 'Editar usuario')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextFormField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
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
            controller: _correo,
            enabled: _nuevo,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Correo',
              helperText: _nuevo ? null : 'El correo es el usuario de acceso; no se cambia.',
            ),
            validator: validarCorreo,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Rol>(
            initialValue: _rol,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: [
              for (final r in Rol.values)
                DropdownMenuItem(value: r, child: Text(r.etiqueta)),
            ],
            onChanged: (v) => setState(() => _rol = v ?? _rol),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<EstadoCuenta>(
            initialValue: _estado,
            decoration: const InputDecoration(labelText: 'Estado'),
            items: [
              for (final s in EstadoCuenta.values)
                DropdownMenuItem(value: s, child: Text(s.etiqueta)),
            ],
            onChanged: (v) => setState(() => _estado = v ?? _estado),
          ),
          if (_nuevo) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _contrasena,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña inicial',
                helperText: 'Se guarda cifrada. Compártela en persona.',
              ),
              validator: validarContrasena,
            ),
          ],
          const SizedBox(height: 18),
          BotonPrincipal(
            texto: _nuevo ? 'Crear cuenta' : 'Guardar cambios',
            icono: Icons.save_outlined,
            cargando: _guardando,
            onPressed: _guardar,
          ),
          if (!_nuevo) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _restablecer,
              icon: const Icon(Icons.lock_reset),
              label: const Text('Enviar correo para cambiar contraseña'),
            ),
            const SizedBox(height: 6),
            const Text(
              'Por seguridad la contraseña nunca se muestra.',
              style: TextStyle(color: gris, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    ),
  );
}
