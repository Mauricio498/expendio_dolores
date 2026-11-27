import 'package:flutter/material.dart';

import '../modelos/error_negocio.dart';
import 'tema.dart';

void mostrarMensaje(BuildContext context, String texto, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? const Color(0xFFB3261E)
            : const Color(0xFF243447),
      ),
    );
}

/// Ejecuta una acción del estado y muestra el resultado o el error.
/// Regresa true si terminó bien.
Future<bool> ejecutar(
  BuildContext context,
  Future<void> Function() accion, {
  String? exito,
}) async {
  try {
    await accion();
    if (context.mounted && exito != null) mostrarMensaje(context, exito);
    return true;
  } on ErrorNegocio catch (e) {
    if (context.mounted) mostrarMensaje(context, e.mensaje, error: true);
  } on StateError catch (e) {
    if (context.mounted) mostrarMensaje(context, e.message, error: true);
  } catch (e) {
    if (context.mounted) {
      mostrarMensaje(context, 'Ocurrió un error: $e', error: true);
    }
  }
  return false;
}

Future<bool> confirmar(
  BuildContext context,
  String titulo,
  String mensaje, {
  String aceptar = 'Aceptar',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(aceptar),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Diálogo con un campo de texto. Regresa null si se cancela.
Future<String?> pedirTexto(
  BuildContext context,
  String titulo, {
  String etiqueta = 'Comentario',
  String inicial = '',
  bool obligatorio = true,
}) => showDialog<String>(
  context: context,
  builder: (_) => _DialogoTexto(
    titulo: titulo,
    etiqueta: etiqueta,
    inicial: inicial,
    obligatorio: obligatorio,
  ),
);

/// El diálogo es dueño de su controller y lo libera en su propio dispose(),
/// cuando ya terminó la animación de cierre.
class _DialogoTexto extends StatefulWidget {
  final String titulo, etiqueta, inicial;
  final bool obligatorio;
  const _DialogoTexto({
    required this.titulo,
    required this.etiqueta,
    required this.inicial,
    required this.obligatorio,
  });

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final _c = TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLines: 3,
      decoration: InputDecoration(labelText: widget.etiqueta),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () {
          if (widget.obligatorio && _c.text.trim().isEmpty) return;
          Navigator.pop(context, _c.text.trim());
        },
        child: const Text('Aceptar'),
      ),
    ],
  );
}

void irA(BuildContext context, Widget pantalla) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));

class BotonPrincipal extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  final bool cargando;
  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: FilledButton.icon(
      onPressed: cargando ? null : onPressed,
      icon: cargando
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icono ?? Icons.arrow_forward, size: 18),
      label: Text(texto),
      style: FilledButton.styleFrom(
        backgroundColor: azul,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

class Encabezado extends StatelessWidget {
  final String titulo, subtitulo;
  const Encabezado(this.titulo, this.subtitulo, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: tinta,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitulo, style: const TextStyle(fontSize: 12, color: gris)),
      ],
    ),
  );
}

class Seccion extends StatelessWidget {
  final String texto;
  final Widget? accion;
  const Seccion(this.texto, {super.key, this.accion});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ),
        ?accion,
      ],
    ),
  );
}

class Metrica extends StatelessWidget {
  final String titulo, valor;
  final IconData icono;
  final Color color;
  const Metrica(
    this.titulo,
    this.valor,
    this.icono, {
    super.key,
    this.color = azul,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: .12),
            foregroundColor: color,
            child: Icon(icono, size: 20),
          ),
          const SizedBox(width: 10),
                    Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valor,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  titulo,
                  style: const TextStyle(fontSize: 11, color: gris, height: 1.15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Dos métricas por renglón.
class RejillaMetricas extends StatelessWidget {
  final List<Metrica> metricas;
  const RejillaMetricas(this.metricas, {super.key});

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    childAspectRatio: 1.75,
    children: metricas,
  );
}

class TarjetaNavegacion extends StatelessWidget {
  final String titulo, subtitulo;
  final IconData icono;
  final VoidCallback onTap;
  const TarjetaNavegacion(
    this.titulo,
    this.subtitulo,
    this.icono,
    this.onTap, {
    super.key,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icono, color: azul),
      title: Text(
        titulo,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitulo),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class MensajeVacio extends StatelessWidget {
  final String texto;
  final IconData icono;
  const MensajeVacio(this.texto, {super.key, this.icono = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
    child: Column(
      children: [
        Icon(icono, size: 42, color: gris),
        const SizedBox(height: 8),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(color: gris),
        ),
      ],
    ),
  );
}

class Etiqueta extends StatelessWidget {
  final String texto;
  final Color color;
  const Etiqueta(this.texto, this.color, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      texto,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );
}

/// Renglón "etiqueta: valor" para pantallas de detalle.
class Dato extends StatelessWidget {
  final String etiqueta, valor;
  const Dato(this.etiqueta, this.valor, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(etiqueta, style: const TextStyle(color: gris)),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
