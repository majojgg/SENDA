import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../core/riasec.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../tema/tema_app.dart';

/// Borde inferior «táctil» de los botones y tarjetas del prototipo.
Color sombraDe(BuildContext context, Color fondo) =>
    Color.alphaBlend(context.colores.onSurface.withValues(alpha: 0.28), fondo);

/// Botón grande del prototipo: verde (principal) o blanco con borde (secundario).
class BotonSenda extends StatelessWidget {
  const BotonSenda(this.texto, {super.key, required this.alTocar, this.secundario = false});

  final String texto;
  final VoidCallback? alTocar;
  final bool secundario;

  @override
  Widget build(BuildContext context) {
    final activo = alTocar != null;
    final fondo = secundario
        ? context.colores.surfaceContainerLow
        : activo
        ? context.colores.primary
        : Color.alphaBlend(context.colores.primary.withValues(alpha: 0.4), context.colores.surface);
    final tinta = secundario ? context.colores.primary : context.colores.onPrimary;
    return Semantics(
      button: true,
      enabled: activo,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: secundario ? context.colores.outlineVariant : sombraDe(context, fondo),
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: fondo,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: secundario ? BorderSide(color: context.colores.outlineVariant, width: 2) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: alTocar,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              alignment: Alignment.center,
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: SendaTexto.titulo(context, size: 17, color: tinta),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opción de color con borde inferior (respuestas de la sesión y mini retos).
class OpcionColor extends StatelessWidget {
  const OpcionColor({
    super.key,
    required this.texto,
    required this.acento,
    required this.icono,
    required this.alTocar,
    this.vertical = false,
  });

  final String texto;
  final Acento acento;
  final IconData icono;
  final VoidCallback alTocar;

  /// Icono arriba (tarjeta del reto) en lugar de a la izquierda (chat).
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final fondo = context.acentos.fondo(acento);
    final tinta = context.acentos.texto(acento);
    final cuadro = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: vertical ? Colors.transparent : context.colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icono, size: vertical ? 26 : 20, color: tinta),
    );
    final etiqueta = Text(
      texto,
      style: SendaTexto.cuerpo(
        size: vertical ? 14 : 15,
        peso: 800,
        color: vertical ? tinta : context.colores.onSurface,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: sombraDe(context, fondo), offset: const Offset(0, 4))],
      ),
      child: Material(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: vertical
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [cuadro, const SizedBox(height: 6), etiqueta],
                  )
                : Row(
                    children: [
                      cuadro,
                      const SizedBox(width: 12),
                      Expanded(child: etiqueta),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Barra superior con X y progreso (registro y sesión).
class BarraCerrar extends StatelessWidget {
  const BarraCerrar({super.key, required this.progreso, this.accion, this.etiquetaProgreso});

  final double progreso;
  final Widget? accion;
  final String? etiquetaProgreso;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: context.t.appCerrar,
            icon: Icon(Icons.close_rounded, color: context.colores.onSurfaceVariant),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 12,
                backgroundColor: context.colores.outlineVariant,
                semanticsLabel: etiquetaProgreso,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ?accion,
        ],
      ),
    );
  }
}

/// Corazón: abre la hoja de apoyo (DECE y emergencias).
class BotonApoyo extends StatelessWidget {
  const BotonApoyo({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.t.appApoyo,
      style: IconButton.styleFrom(backgroundColor: context.acentos.fondo(Acento.rosa)),
      icon: Icon(Icons.favorite_border_rounded, color: context.acentos.texto(Acento.rosa)),
      onPressed: () => mostrarApoyo(context),
    );
  }
}

Future<void> mostrarApoyo(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BroteAvatar(tamano: 48),
              const SizedBox(width: 12),
              Expanded(child: Text(context.t.appApoyoTitulo, style: SendaTexto.titulo(context, size: 20))),
            ],
          ),
          const SizedBox(height: 14),
          Text(context.t.appApoyoDece, style: SendaTexto.cuerpo(size: 15, peso: 700)),
          const SizedBox(height: 10),
          Text(
            context.t.appApoyoEmergencia,
            style: SendaTexto.cuerpo(size: 15, peso: 800, color: context.colores.error),
          ),
          const SizedBox(height: 10),
          Text(context.t.appApoyoLimite, style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant)),
          const SizedBox(height: 18),
          BotonSenda(context.t.appEntendido, alTocar: () => Navigator.of(context).pop()),
        ],
      ),
    ),
  ),
);

/// Icono de cada tipo RIASEC en los mini retos.
const iconoRiasec = <String, IconData>{
  'R': Icons.handyman_outlined,
  'I': Icons.search_rounded,
  'A': Icons.palette_outlined,
  'S': Icons.favorite_border_rounded,
  'E': Icons.campaign_outlined,
  'C': Icons.checklist_rounded,
};

Acento acentoRiasec(String letra) => tipoPorLetra(letra).acento;

/// Icono y color de cada carrera del catálogo.
const estiloCarrera = <String, (IconData, Acento)>{
  'psicologia': (Icons.psychology_outlined, Acento.celeste),
  'marketing': (Icons.campaign_outlined, Acento.amarillo),
  'sistemas': (Icons.computer_rounded, Acento.lila),
  'derecho': (Icons.gavel_rounded, Acento.rosa),
  'contabilidad': (Icons.calculate_outlined, Acento.amarillo),
  'agroecologia': (Icons.eco_outlined, Acento.verde),
  'mecanica': (Icons.build_outlined, Acento.durazno),
  'alimentos': (Icons.restaurant_rounded, Acento.durazno),
  'educacion': (Icons.menu_book_outlined, Acento.verde),
  'promocion': (Icons.groups_outlined, Acento.rosa),
  'cultural': (Icons.theater_comedy_outlined, Acento.lila),
};
