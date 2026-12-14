import 'package:flutter/material.dart';

import '../services/api_simulada.dart';
import 'idioma.dart';
import 'recursos.dart';
import 'tema.dart';
import '../tema/tema_app.dart';

/// Tarjeta redondeada con borde y sombra "táctil", como en el prototipo.
class TarjetaSenda extends StatelessWidget {
  const TarjetaSenda({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  /// Si es null usa surfaceContainerLow del tema (blanco en claro, gris verdoso en oscuro).
  final Color? color;
  final EdgeInsetsGeometry padding;

  /// Si se da, toda la tarjeta se puede tocar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tarjeta = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colores.outlineVariant, width: 2),
        boxShadow: [BoxShadow(color: context.colores.outlineVariant, offset: Offset(0, 4))],
      ),
      child: child,
    );
    return onTap == null ? tarjeta : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: tarjeta);
  }
}

/// Brote, la mascota, dentro de un círculo verde.
///
/// La imagen cambia con el modo: en oscuro se usa la versión sobre fondo verde
/// bosque (Imagenes.broteSegun lee Theme.of(context).brightness).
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
        border: Border.all(color: context.colores.primaryContainer, width: 2),
      ),
      child: ClipOval(
        child: Image.asset(
          Imagenes.broteSegun(context),
          fit: BoxFit.cover,
          // Brote es decorativo: el texto que lo acompaña ya dice quién habla.
          excludeFromSemantics: true,
        ),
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
    this.colorIcono,
  });

  final String titulo;
  final String detalle;
  final IconData? icono;
  final bool mostrarBrote;
  final String? etiquetaBoton;
  final VoidCallback? onBoton;
  /// Si es null usa el color de error del tema.
  final Color? colorIcono;

  @override
  Widget build(BuildContext context) {
    final colorIcono = this.colorIcono ?? context.colores.error;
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
            Text(titulo, textAlign: TextAlign.center, style: SendaTexto.titulo(context, size: 22)),
            const SizedBox(height: 8),
            Text(
              detalle,
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 15, color: context.colores.onSurfaceVariant),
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
    if (!api.demo) return const SizedBox.shrink();
    return ValueListenableBuilder<ModoApi>(
      valueListenable: api.modo,
      builder: (context, actual, _) => PopupMenuButton<ModoApi>(
        tooltip: context.t.modoDemoTooltip,
        icon: Icon(Icons.science_outlined, color: context.colores.onSecondaryContainer),
        initialValue: actual,
        onSelected: (modo) {
          api.modo.value = modo;
          alCambiar();
        },
        itemBuilder: (_) => [
          PopupMenuItem<ModoApi>(
            enabled: false,
            child: Text(context.t.modoDemoTitulo),
          ),
          for (final modo in ModoApi.values)
            CheckedPopupMenuItem<ModoApi>(
              value: modo,
              checked: modo == actual,
              child: Text(_etiqueta(context.t, modo)),
            ),
        ],
      ),
    );
  }
}

String _etiqueta(AppLocalizations t, ModoApi modo) => switch (modo) {
      ModoApi.normal => t.modoNormal,
      ModoApi.lento => t.modoLento,
      ModoApi.error => t.modoError,
      ModoApi.vacio => t.modoVacio,
    };

/// Menú para elegir el idioma de la app: el del teléfono, español o inglés.
///
/// Cambia [idiomaElegido]; el MaterialApp lo escucha y aplica el locale en vivo.
/// Los nombres de los idiomas van en su propio idioma («Español», «English»), como
/// en los ajustes del teléfono, para que cualquiera encuentre el suyo.
class MenuIdioma extends StatelessWidget {
  const MenuIdioma({super.key});

  static const _opciones = [null, Locale('es'), Locale('en')];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: idiomaElegido,
      builder: (context, actual, _) => PopupMenuButton<int>(
        tooltip: context.t.idiomaTooltip,
        icon: Icon(Icons.translate_rounded, color: context.colores.onSecondaryContainer),
        onSelected: (i) => idiomaElegido.value = _opciones[i],
        itemBuilder: (_) => [
          for (var i = 0; i < _opciones.length; i++)
            CheckedPopupMenuItem<int>(
              value: i,
              checked: _opciones[i] == actual,
              child: Text(switch (_opciones[i]?.languageCode) {
                null => context.t.idiomaTelefono,
                'es' => context.t.idiomaEspanol,
                _ => context.t.idiomaIngles,
              }),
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
              tooltip: context.t.volver,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back_rounded, color: context.colores.onSecondaryContainer),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (arriba != null) ...[arriba!, const SizedBox(height: 6)],
              Text(titulo, style: SendaTexto.titulo(context, size: 26)),
              if (subtitulo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitulo!,
                    style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
        const MenuIdioma(),
        ?accion,
      ],
    );
  }
}
