import 'package:flutter/material.dart';

import '../data/demo_store.dart';
import '../shared/widgets.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  Future<void> _recover(BuildContext context) async {
    final c = TextEditingController(text: email.text);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recuperar acceso'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Correo de la cuenta'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final exists = DemoStore.instance.users.any(
                (u) => u.email.toLowerCase() == c.text.trim().toLowerCase(),
              );
              Navigator.pop(ctx);
              feedback(
                context,
                exists
                    ? 'Esta versión no envía correos. Un administrador puede cambiar la contraseña desde Usuarios.'
                    : 'No se encontró una cuenta con ese correo.',
                error: !exists,
              );
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    c.dispose();
  }

  final keyForm = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool hide = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && DemoStore.instance.user != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void enter() {
    if (!keyForm.currentState!.validate()) {
      feedback(context, 'Revisa los campos señalados.', error: true);
      return;
    }
    if (!DemoStore.instance.login(email.text, password.text)) {
      feedback(context, 'Correo o contraseña incorrectos.', error: true);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: keyForm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.storefront,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Expendio Dolores',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Expendio de productos de panificación',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Iniciar sesión',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) =>
                        v == null ||
                            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(v.trim())
                        ? 'Ingresa un correo válido.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: password,
                    obscureText: hide,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => hide = !hide),
                        icon: Icon(
                          hide ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Ingresa tu contraseña.'
                        : null,
                    onFieldSubmitted: (_) => enter(),
                  ),
                  const SizedBox(height: 17),
                  PrimaryButton(
                    text: 'Entrar',
                    icon: Icons.login,
                    onPressed: enter,
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('¿No tienes cuenta? Registrarse'),
                  ),
                  TextButton(
                    onPressed: () => _recover(context),
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Cuentas de demostración (contraseña: 123456)\n\nCliente: cliente@expendiodolores.mx\nPersonal: personal@expendiodolores.mx\nRepartidor: repartidor@expendiodolores.mx\nAdministrador: admin@expendiodolores.mx',
                      style: TextStyle(fontSize: 11, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
