import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../core/tema.dart';
import '../tema/tema_app.dart';

/// Botón «Guardar en mis opciones». Su único estado propio es si está enviando:
/// la oferta (guardada o no) vive en la pantalla, que es quien la devuelve al volver.
class BotonGuardar extends StatefulWidget {
  const BotonGuardar({super.key, required this.guardada, required this.alPresionar});
  final bool guardada;
  final Future<void> Function() alPresionar;

  @override
  State<BotonGuardar> createState() => _BotonGuardarState();
}

class _BotonGuardarState extends State<BotonGuardar> {
  bool _enviando = false;

  Future<void> _presionar() async {
    setState(() => _enviando = true);
    await widget.alPresionar();
    if (!mounted) return;
    setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final guardada = widget.guardada;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _enviando ? null : _presionar,
        style: FilledButton.styleFrom(
          backgroundColor: guardada ? context.colores.primaryContainer : context.colores.primary,
          foregroundColor: guardada ? context.colores.primary : context.colores.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        icon: _enviando
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
            : Icon(guardada ? Icons.bookmark_rounded : Icons.bookmark_add_outlined),
        label: Text(
          _enviando ? context.t.guardando : (guardada ? context.t.enMisOpcionesQuitar : context.t.guardarEnOpciones),
          style: SendaTexto.cuerpo(size: 15, peso: 800, color: guardada ? context.colores.primary : context.colores.onPrimary),
        ),
      ),
    );
  }
}
