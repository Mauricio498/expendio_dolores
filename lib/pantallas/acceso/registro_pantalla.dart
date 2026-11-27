import 'package:flutter/material.dart';

import '../../logica/validaciones.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../principal/principal_pantalla.dart';

/// Registro de CLIENTE. Las cuentas de Personal, Repartidor y Administrador
/// las crea el administrador desde Usuarios.
class RegistroPantalla extends StatefulWidget {
  const RegistroPantalla({super.key});
  @override
  State<RegistroPantalla> createState() => _RegistroPantallaState();
}

class _RegistroPantallaState extends State<RegistroPantalla> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    for (final c in [_nombre, _telefono, _correo, _contrasena, _confirmacion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _cargando = true);
    final ok = await ejecutar(
      context,
      () => EstadoScope.leer(context).registrarCliente(
        nombre: _nombre.text,
        telefono: _telefono.text,
        correo: _correo.text,
        contrasena: _contrasena.text,
      ),
      exito: '¡Cuenta creada!',
    );
    if (!mounted) return;
    setState(() => _cargando = false);
    if (ok) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PrincipalPantalla()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Crear cuenta')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Encabezado(
            'Registro de cliente',
            'Tu contraseña se guarda cifrada (hash); nadie puede leerla.',
          ),
          TextFormField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nombre completo'),
            validator: (v) => validarRequerido(v, 'El nombre'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _telefono,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Teléfono (10 dígitos)'),
            validator: validarTelefono,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo'),
            validator: validarCorreo,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _contrasena,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Contraseña',
              helperText: 'Mínimo 8 caracteres, con letras y números',
            ),
            validator: validarContrasena,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmacion,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirmar contraseña'),
            validator: (v) =>
                v != _contrasena.text ? 'Las contraseñas no coinciden' : null,
          ),
          const SizedBox(height: 20),
          BotonPrincipal(
            texto: 'Registrarme',
            icono: Icons.person_add_alt,
            cargando: _cargando,
            onPressed: _registrar,
          ),
        ],
      ),
    ),
  );
}
