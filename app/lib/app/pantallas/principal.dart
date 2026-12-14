import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../tema/tema_app.dart';
import '../estado.dart';
import 'carreras.dart';
import 'inicio.dart';
import 'perfil.dart';
import 'sesion.dart';

/// Las cuatro pestañas del prototipo: Senda, Brote, Perfil y Carreras.
/// Barra abajo en teléfono vertical; riel a la izquierda desde 600 de ancho.
class Principal extends StatefulWidget {
  const Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  final _pila = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final ancha = MediaQuery.sizeOf(context).width >= 600;
    return ValueListenableBuilder<int>(
      valueListenable: estado.pestana,
      builder: (context, actual, _) {
        final pila = IndexedStack(
          key: _pila,
          index: actual == 0 ? 0 : actual - 1,
          children: const [Inicio(), Perfil(), Carreras()],
        );
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ancha
                ? Row(
                    children: [
                      BarraSenda(actual: actual, vertical: true, alElegir: (i) => elegirPestana(context, i)),
                      Expanded(child: pila),
                    ],
                  )
                : pila,
          ),
          bottomNavigationBar: ancha ? null : BarraSenda(actual: actual, alElegir: (i) => elegirPestana(context, i)),
        );
      },
    );
  }
}

/// «Brote» no es una pestaña: abre la sesión que toca, a pantalla completa.
void elegirPestana(BuildContext context, int i) {
  final estado = Senda.de(context);
  if (i == 1) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => PantallaSesion(numero: estado.motor.sesionActual ?? 5)));
    return;
  }
  estado.pestana.value = i;
}

class BarraSenda extends StatelessWidget {
  const BarraSenda({super.key, required this.actual, required this.alElegir, this.vertical = false});

  final int actual;
  final ValueChanged<int> alElegir;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final destinos = [
      (Icons.spa_outlined, context.t.appTabSenda),
      (Icons.chat_bubble_outline_rounded, context.t.appTabBrote),
      (Icons.hexagon_outlined, context.t.appTabPerfil),
      (Icons.school_outlined, context.t.appTabCarreras),
    ];
    Widget destino(int i) {
      final elegido = i == actual;
      final color = elegido ? context.colores.primary : context.colores.onSurfaceVariant;
      return Semantics(
        selected: elegido,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => alElegir(i),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: elegido ? context.colores.secondaryContainer : null,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: elegido ? context.colores.primaryContainer : Colors.transparent, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(destinos[i].$1, color: color),
                const SizedBox(height: 2),
                // El rótulo no crece sin límite: con letra al 200 % la barra taparía la pantalla.
                Text(
                  destinos[i].$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                  style: SendaTexto.cuerpo(size: 12, peso: 800, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final decoracion = BoxDecoration(
      color: context.colores.surfaceContainerLow,
      border: Border(
        top: vertical ? BorderSide.none : BorderSide(color: context.colores.outlineVariant, width: 2),
        right: vertical ? BorderSide(color: context.colores.outlineVariant, width: 2) : BorderSide.none,
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: decoracion,
        child: vertical
            ? SizedBox(
                width: 100,
                height: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        SizedBox(width: double.infinity, child: destino(i)),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              )
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                  child: Row(children: [for (var i = 0; i < 4; i++) Expanded(child: destino(i))]),
                ),
              ),
      ),
    );
  }
}
