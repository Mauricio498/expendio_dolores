import 'package:flutter/material.dart';

import '../../logica/filtros.dart';
import '../../modelos/enums.dart';
import '../../widgets/comunes.dart';
import '../../widgets/estado_scope.dart';
import '../../widgets/tema.dart';
import 'usuario_formulario_pantalla.dart';

/// Lista de usuarios (solo Administrador): buscar, crear, editar y
/// activar o suspender cuentas.
class UsuariosPantalla extends StatefulWidget {
  const UsuariosPantalla({super.key});
  @override
  State<UsuariosPantalla> createState() => _UsuariosPantallaState();
}

class _UsuariosPantallaState extends State<UsuariosPantalla> {
  final _buscar = TextEditingController();
  Rol? _rol;

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Color _colorEstado(EstadoCuenta e) => switch (e) {
    EstadoCuenta.activo => Colors.green,
    EstadoCuenta.inactivo => Colors.orange,
    EstadoCuenta.suspendido => Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    final e = EstadoScope.de(context);
    final lista = filtrarUsuarios(e.usuarios, texto: _buscar.text, rol: _rol)
      ..sort((a, b) => a.nombre.compareTo(b.nombre));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nuevo-usuario',
        onPressed: () => irA(context, const UsuarioFormularioPantalla()),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Usuario'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          const Encabezado('Usuarios y roles', 'Solo visible para el administrador.'),
          TextField(
            controller: _buscar,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar por nombre, correo o teléfono',
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: _rol == null,
                onSelected: (_) => setState(() => _rol = null),
              ),
              for (final r in Rol.values)
                ChoiceChip(
                  label: Text(r.etiqueta),
                  selected: _rol == r,
                  onSelected: (_) => setState(() => _rol = r),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (lista.isEmpty)
            const MensajeVacio('Sin resultados.')
          else
            for (final u in lista)
              Card(
                child: ListTile(
                  title: Text(u.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${u.correo}\n${u.telefono} · ${u.rol.etiqueta}',
                    style: const TextStyle(color: gris),
                  ),
                  isThreeLine: true,
                  trailing: Etiqueta(u.estado.etiqueta, _colorEstado(u.estado)),
                  onTap: () => irA(context, UsuarioFormularioPantalla(usuario: u)),
                ),
              ),
        ],
      ),
    );
  }
}
