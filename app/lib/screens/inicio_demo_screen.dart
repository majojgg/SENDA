import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import 'integrantes.dart';
import 'menu_integrante_screen.dart';
import 'muestra_tipografica_screen.dart';
import '../tema/tema_app.dart';

/// Pantalla principal: portada y un destino por integrante.
///
/// Diseño adaptable: con menos de 600 de ancho usa NavigationBar abajo; desde 600,
/// NavigationRail a la izquierda.
class InicioDemoScreen extends StatefulWidget {
  const InicioDemoScreen({super.key});

  @override
  State<InicioDemoScreen> createState() => _InicioDemoScreenState();
}

class _InicioDemoScreenState extends State<InicioDemoScreen> {
  int _indice = 0;

  /// La misma pila pasa de la barra al riel al girar: con la GlobalKey Flutter la
  /// mueve en lugar de crearla de nuevo, y cada pestaña conserva su estado (scroll).
  final _pila = GlobalKey();

  @override
  Widget build(BuildContext context) {
    // Medimos con MediaQuery.sizeOf porque la barra o el riel dependen del ancho de toda
    // la ventana (no de un hijo), y sizeOf solo reconstruye cuando cambia el tamaño.
    // 600 es el límite entre las clases de ventana «compacta» y «mediana» de Material 3:
    // un teléfono vertical queda por debajo; uno horizontal, una tableta o una ventana
    // ancha quedan por encima. No preguntamos qué dispositivo es, solo cuánto espacio hay.
    final ancha = MediaQuery.sizeOf(context).width >= 600;

    final pila = IndexedStack(
      key: _pila,
      index: _indice,
      children: [
        _Portada(alElegir: (i) => setState(() => _indice = i + 1)),
        for (final integrante in integrantes) MenuIntegranteScreen(integrante: integrante),
      ],
    );
    void elegir(int i) => setState(() => _indice = i);

    if (!ancha) {
      return Scaffold(
        body: pila,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: elegir,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: context.t.navInicio,
            ),
            for (final integrante in integrantes)
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                label: integrante.nombre.split(' ').first,
              ),
          ],
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: _indice,
              onDestinationSelected: elegir,
              labelType: NavigationRailLabelType.all,
              leading: const Padding(padding: EdgeInsets.only(top: 8), child: BroteAvatar(tamano: 40)),
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: Text(context.t.navInicio),
                ),
                for (final integrante in integrantes)
                  NavigationRailDestination(
                    icon: const Icon(Icons.person_outline_rounded),
                    label: Text(integrante.nombre.split(' ').first),
                  ),
              ],
            ),
            VerticalDivider(width: 1, color: context.colores.outlineVariant),
            Expanded(child: pila),
          ],
        ),
      ),
    );
  }
}

/// Contenido de la pestaña «Inicio». En pantallas anchas se limita a 640 de ancho
/// para que las líneas de texto no queden demasiado largas.
class _Portada extends StatelessWidget {
  const _Portada({required this.alElegir});
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              // Idioma de la app y muestra tipográfica de la fuente del cliente (GPE S7).
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: context.t.muestraTooltip,
                    icon: Icon(Icons.text_fields_rounded, color: context.colores.onSecondaryContainer),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const MuestraTipograficaScreen()),
                    ),
                  ),
                  const MenuIdioma(),
                ],
              ),
              const Center(child: BroteAvatar(tamano: 150)),
              const SizedBox(height: 16),
              Text(
                context.t.marca,
                textAlign: TextAlign.center,
                style: SendaTexto.titulo(context, size: 44, color: context.colores.primary),
              ),
              const SizedBox(height: 6),
              Text(
                context.t.portadaLema,
                textAlign: TextAlign.center,
                style: SendaTexto.cuerpo(size: 16, peso: 700),
              ),
              const SizedBox(height: 4),
              Text(
                context.t.portadaSubtitulo,
                textAlign: TextAlign.center,
                style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              for (var i = 0; i < integrantes.length; i++) ...[
                _Entrada(integrante: integrantes[i], alTocar: () => alElegir(i)),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 6),
              Text(
                context.t.portadaNota,
                textAlign: TextAlign.center,
                style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Entrada extends StatelessWidget {
  const _Entrada({required this.integrante, required this.alTocar});
  final Integrante integrante;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: alTocar,
      child: TarjetaSenda(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: context.acentos.fondo(integrante.acento),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.person_outline_rounded, color: context.acentos.texto(integrante.acento)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    integrante.nombre,
                    style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.acentos.texto(integrante.acento)),
                  ),
                  Text(context.t.misDosPantallas(integrante.nombre.split(' ').first), style: SendaTexto.titulo(context, size: 18)),
                  Text(
                    integrante.pantallas.map((p) => p.titulo(context.t)).join(' · '),
                    style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.colores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
