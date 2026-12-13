import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../core/widgets.dart';
import '../tema/tema_app.dart';

/// Muestra tipográfica: cada peso de la fuente del cliente que usa el tema.
///
/// Sirve para comprobar en el teléfono que la negrita es real: cada peso es un
/// archivo estático propio, declarado con su weight en pubspec.yaml. Ningún texto de
/// esta pantalla fija fontFamily: todo sale del tema (ThemeData y su textTheme).
class MuestraTipograficaScreen extends StatelessWidget {
  const MuestraTipograficaScreen({super.key});

  /// Pesos declarados para Nunito Sans en pubspec.yaml.
  static const _pesosCuerpo = [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
    FontWeight.w900,
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final estilos = Theme.of(context).textTheme;
    final rotulo = estilos.labelMedium?.copyWith(color: context.colores.onSurfaceVariant);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                EncabezadoPantalla(titulo: t.muestraTitulo, subtitulo: t.muestraSubtitulo),
                const SizedBox(height: 16),
                TarjetaSenda(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.muestraTitulos, style: estilos.titleMedium),
                      const SizedBox(height: 10),
                      Text(t.muestraPeso(Fuentes.titulos, 600), style: rotulo),
                      // headlineSmall ya trae Fredoka 600 desde el tema (tema_app.dart).
                      Text(t.muestraFrase, style: estilos.headlineSmall),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TarjetaSenda(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.muestraCuerpo, style: estilos.titleMedium),
                      for (final peso in _pesosCuerpo) ...[
                        const SizedBox(height: 12),
                        Text(t.muestraPeso(Fuentes.cuerpo, peso.value), style: rotulo),
                        // Solo se cambia el peso: la familia llega del tema (fontFamily del ThemeData).
                        Text(t.muestraFrase, style: estilos.bodyLarge?.copyWith(fontSize: 18, fontWeight: peso)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(t.muestraNota, style: estilos.bodySmall?.copyWith(color: context.colores.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
