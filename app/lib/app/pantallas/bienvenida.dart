import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import 'acceso.dart';

/// Pantalla 1 del prototipo: Brote, el lema y las dos entradas.
class Bienvenida extends StatefulWidget {
  const Bienvenida({super.key});

  @override
  State<Bienvenida> createState() => _BienvenidaState();
}

class _BienvenidaState extends State<Bienvenida> {
  bool _saludando = false;

  Widget _circulo(Acento acento, double tamano) => IgnorePointer(
    child: Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(shape: BoxShape.circle, color: context.acentos.fondo(acento).withValues(alpha: 0.55)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final fondo = context.colores.surface;
    Color mezcla(Acento a, double alfa) => Color.alphaBlend(context.acentos.fondo(a).withValues(alpha: alfa), fondo);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [mezcla(Acento.celeste, 0.55), mezcla(Acento.verde, 0.4), fondo],
          ),
        ),
        child: Stack(
          children: [
            Positioned(top: -50, right: -60, child: _circulo(Acento.amarillo, 200)),
            Positioned(top: 270, right: -70, child: _circulo(Acento.durazno, 150)),
            Positioned(top: 340, left: -110, child: _circulo(Acento.lila, 200)),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                          child: Column(
                            children: [
                              const Spacer(),
                              GestureDetector(
                                onTap: () => setState(() => _saludando = !_saludando),
                                child: AnimatedScale(
                                  scale: _saludando ? 1.07 : 1,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOutBack,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: context.colores.surfaceContainerLow.withValues(alpha: 0.7),
                                    ),
                                    child: const BroteAvatar(tamano: 220),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                context.t.marca,
                                style: SendaTexto.titulo(
                                  context,
                                  size: 52,
                                  color: context.colores.primary,
                                ).copyWith(letterSpacing: 3),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                context.t.portadaLema,
                                textAlign: TextAlign.center,
                                style: SendaTexto.cuerpo(size: 17, peso: 800),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _saludando ? context.t.appSaludoBrote : context.t.appTocaBrote,
                                textAlign: TextAlign.center,
                                style: SendaTexto.cuerpo(size: 13, peso: 700, color: context.colores.onSurfaceVariant),
                              ),
                              const Spacer(),
                              const SizedBox(height: 24),
                              BotonSenda(
                                context.t.appEmpezar,
                                alTocar: () =>
                                    Navigator.of(context)
                                        .push(MaterialPageRoute<void>(builder: (_) => const Registro())),
                              ),
                              const SizedBox(height: 14),
                              BotonSenda(
                                context.t.appYaTengoCuenta,
                                secundario: true,
                                alTocar: () =>
                                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Entrar())),
                              ),
                              const Align(alignment: Alignment.center, child: MenuIdioma()),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
