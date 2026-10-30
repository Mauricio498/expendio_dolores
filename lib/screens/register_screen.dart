import 'package:flutter/material.dart';

import '../data/demo_store.dart';
import '../shared/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      phone = TextEditingController(),
      email = TextEditingController(),
      pass = TextEditingController(),
      confirm = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    pass.dispose();
    confirm.dispose();
    super.dispose();
  }

  void register() {
    if (!form.currentState!.validate()) {
      feedback(context, 'Hay datos por corregir.', error: true);
      return;
    }
    final ok = DemoStore.instance.registerClient(
      name.text,
      phone.text,
      email.text,
      pass.text,
    );
    if (!ok) {
      feedback(context, 'Ya existe una cuenta con ese correo.', error: true);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cuenta de demostración creada'),
        content: const Text(
          'La cuenta de cliente se agregó a la memoria de esta ejecución. No se almacena en una base de datos y se perderá al cerrar la aplicación.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Volver al acceso'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Registro de cliente')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Heading(
            'Crear cuenta de cliente',
            'Las cuentas de Personal, Repartidor y Administrador solo se crean desde administración.',
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre completo'),
            validator: (v) => v == null || v.trim().length < 3
                ? 'Ingresa un nombre válido.'
                : null,
          ),
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Teléfono'),
            validator: (v) =>
                v == null || v.replaceAll(RegExp(r'\D'), '').length < 10
                ? 'Ingresa un teléfono de 10 dígitos.'
                : null,
          ),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo'),
            validator: (v) =>
                v == null ||
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                ? 'Ingresa un correo válido.'
                : null,
          ),
          TextFormField(
            controller: pass,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Contraseña'),
            validator: (v) =>
                v == null || v.length < 6 ? 'Usa al menos 6 caracteres.' : null,
          ),
          TextFormField(
            controller: confirm,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirmar contraseña',
            ),
            validator: (v) =>
                v != pass.text ? 'Las contraseñas no coinciden.' : null,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            text: 'Crear cuenta demo',
            icon: Icons.person_add_alt_1,
            onPressed: register,
          ),
          const SizedBox(height: 10),
          const Text(
            'Alcance de prototipo: sin servidor ni base de datos. Las contraseñas se mantienen en memoria y no son adecuadas para uso real.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
