import 'package:flutter/material.dart';

import '../services/api_simulada.dart';
import 'tema.dart';

/// Tarjeta redondeada con borde y sombra "táctil", como en el prototipo.
class TarjetaSenda extends StatelessWidget {
  const TarjetaSenda({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  /// Si se da, toda la tarjeta se puede tocar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tarjeta = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: SendaColores.borde, width: 2),
        boxShadow: const [BoxShadow(color: SendaColores.borde, offset: Offset(0, 4))],
      ),
      child: child,
    );
    return onTap == null ? tarjeta : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: tarjeta);
  }
}

/// Brote, la mascota, dentro de un círculo verde.
class BroteAvatar extends StatelessWidget {
  const BroteAvatar({super.key, this.tamano = 40});
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: SendaColores.verdeClaro, width: 2),
      ),
      child: ClipOval(
        child: Image.asset('assets/images/brote.png', fit: BoxFit.cover),
      ),
    );
  }
}

/// Pastilla de color (tipo, modalidad, "Preliminar", etc.).
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, required this.fondo, required this.color, this.icono});

  final String texto;
  final Color fondo;
  final Color color;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(texto, style: SendaTexto.cuerpo(size: 12, peso: 800, color: color)),
        ],
      ),
    );
  }
}

/// Estado de error o vacío: ícono, título, detalle y un botón opcional.
class EstadoMensaje extends StatelessWidget {
  const EstadoMensaje({
    super.key,
    required this.titulo,
    required this.detalle,
    this.icono,
    this.mostrarBrote = false,
    this.etiquetaBoton,
    this.onBoton,
    this.colorIcono = SendaColores.coral,
  });

  final String titulo;
  final String detalle;
  final IconData? icono;
  final bool mostrarBrote;
  final String? etiquetaBoton;
  final VoidCallback? onBoton;
  final Color colorIcono;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mostrarBrote)
              const BroteAvatar(tamano: 110)
            else
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorIcono.withValues(alpha: 0.12),
                ),
                child: Icon(icono, size: 42, color: colorIcono),
              ),
            const SizedBox(height: 18),
            Text(titulo, textAlign: TextAlign.center, style: SendaTexto.titulo(size: 22)),
            const SizedBox(height: 8),
            Text(
              detalle,
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 15, color: SendaColores.textoSuave),
            ),
            if (etiquetaBoton != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onBoton,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(etiquetaBoton!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Menú para cambiar el modo de la API simulada y así mostrar cada estado.
class MenuModoDemo extends StatelessWidget {
  const MenuModoDemo({super.key, required this.api, required this.alCambiar});

  final ApiSimulada api;
  final VoidCallback alCambiar;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ModoApi>(
      valueListenable: api.modo,
      builder: (context, actual, _) => PopupMenuButton<ModoApi>(
        tooltip: 'Modo de demostración',
        icon: const Icon(Icons.science_outlined, color: SendaColores.bosque),
        initialValue: actual,
        onSelected: (modo) {
          api.modo.value = modo;
          alCambiar();
        },
        itemBuilder: (_) => [
          const PopupMenuItem<ModoApi>(
            enabled: false,
            child: Text('Modo de demostración de la API'),
          ),
          for (final modo in ModoApi.values)
            CheckedPopupMenuItem<ModoApi>(
              value: modo,
              checked: modo == actual,
              child: Text(modo.etiqueta),
            ),
        ],
      ),
    );
  }
}

/// Encabezado de pantalla: botón atrás (si hay a dónde volver), título y menú de demo.
class EncabezadoPantalla extends StatelessWidget {
  const EncabezadoPantalla({super.key, required this.titulo, this.subtitulo, this.accion, this.arriba});

  final String titulo;
  final String? subtitulo;
  final Widget? accion;
  final Widget? arriba;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (Navigator.of(context).canPop())
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Volver',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded, color: SendaColores.bosque),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (arriba != null) ...[arriba!, const SizedBox(height: 6)],
              Text(titulo, style: SendaTexto.titulo(size: 26)),
              if (subtitulo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitulo!,
                    style: SendaTexto.cuerpo(size: 13, color: SendaColores.textoSuave),
                  ),
                ),
            ],
          ),
        ),
        ?accion,
      ],
    );
  }
}
