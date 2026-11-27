import 'package:flutter/material.dart';

import '../../datos/datos_ejemplo.dart';
import '../../logica/validaciones.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import '../principal/principal_pantalla.dart';
import 'registro_pantalla.dart';

class InicioSesionPantalla extends StatefulWidget {
  const InicioSesionPantalla({super.key});
  @override
  State<InicioSesionPantalla> createState() => _InicioSesionPantallaState();
}

class _InicioSesionPantallaState extends State<InicioSesionPantalla> {
  final _form = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _ocultar = true;
  bool _cargando = false;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _cargando = true);
    final ok = await ejecutar(
      context,
      () => EstadoScope.leer(
        context,
      ).iniciarSesion(_correo.text, _contrasena.text),
    );
    if (!mounted) return;
    setState(() => _cargando = false);
    if (ok) {
      // PrincipalPantalla decide el dashboard según el rol (o el aviso de
      // cuenta inactiva/suspendida).
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PrincipalPantalla()),
        (_) => false,
      );
    }
  }

  Future<void> _recuperar() async {
    final correo = await pedirTexto(
      context,
      'Recuperar acceso',
      etiqueta: 'Correo de tu cuenta',
      inicial: _correo.text,
    );
    if (correo == null || !mounted) return;
    if (validarCorreo(correo) != null) {
      mostrarMensaje(context, 'Escribe un correo válido.', error: true);
      return;
    }
    await ejecutar(context, () async {
      final msg = await EstadoScope.leer(context).recuperarAcceso(correo);
      if (mounted) mostrarMensaje(context, msg);
    });
  }

  void _usarDemo(String correo) {
    _correo.text = correo;
    _contrasena.text = contrasenaDemo;
  }

  @override
  Widget build(BuildContext context) {
    final demo = EstadoScope.leer(context).modoDemo;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.storefront, size: 64, color: azul),
              const SizedBox(height: 12),
              const Encabezado(
                'Iniciar sesión',
                'Pide tu pan desde el celular y síguelo hasta tu puerta.',
              ),
              TextFormField(
                controller: _correo,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: validarCorreo,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contrasena,
                obscureText: _ocultar,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _ocultar = !_ocultar),
                    icon: Icon(
                      _ocultar ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: (v) => validarRequerido(v, 'La contraseña'),
                onFieldSubmitted: (_) => _entrar(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _recuperar,
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              BotonPrincipal(
                texto: 'Entrar',
                icono: Icons.login,
                cargando: _cargando,
                onPressed: _entrar,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => irA(context, const RegistroPantalla()),
                child: const Text('Crear cuenta de cliente'),
              ),
              if (demo) ...[
                const SizedBox(height: 24),
                const Text(
                  'Modo demo · contraseña: $contrasenaDemo',
                  style: TextStyle(color: gris, fontSize: 12),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final (texto, correo) in const [
                      ('Cliente', 'cliente@expendiodolores.mx'),
                      ('Personal', 'personal@expendiodolores.mx'),
                      ('Repartidor', 'repartidor@expendiodolores.mx'),
                      ('Admin', 'admin@expendiodolores.mx'),
                      ('Suspendida', 'suspendido@expendiodolores.mx'),
                    ])
                      ActionChip(
                        label: Text(texto),
                        onPressed: () => _usarDemo(correo),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
