import 'package:flutter/material.dart';

import '../core/tema.dart';
import 'aurora/mini_retos_screen.dart';
import 'aurora/sesion_tutor_screen.dart';
import 'maria/ficha_carrera_screen.dart';
import 'maria/mis_carreras_screen.dart';
import 'steven/detalle_oferta_screen.dart';
import 'steven/donde_estudiar_screen.dart';

/// Una pantalla de la demo de la Fase I.
class PantallaDemo {
  const PantallaDemo({
    required this.titulo,
    required this.detalle,
    required this.icono,
    required this.construir,
  });

  final String titulo;
  final String detalle;
  final IconData icono;
  final WidgetBuilder construir;
}

/// Un integrante del equipo con sus dos pantallas.
class Integrante {
  const Integrante({
    required this.clave,
    required this.nombre,
    required this.rol,
    required this.fondo,
    required this.color,
    required this.pantallas,
  });

  /// Se usa en `--dart-define=PANTALLA=<clave>`.
  final String clave;
  final String nombre;
  final String rol;
  final Color fondo;
  final Color color;
  final List<PantallaDemo> pantallas;
}

/// Cada integrante, con sus dos pantallas. Las carpetas de lib/screens/ siguen este mismo orden.
final integrantes = <Integrante>[
  Integrante(
    clave: 'maria',
    nombre: 'María Guanca',
    rol: 'Líder de la app',
    fondo: SendaColores.celeste,
    color: SendaColores.celesteOscuro,
    pantallas: [
      PantallaDemo(
        titulo: 'Mis carreras',
        detalle: 'Radar RIASEC y top 3 con afinidad',
        icono: Icons.school_outlined,
        construir: (_) => const MisCarrerasScreen(),
      ),
      PantallaDemo(
        titulo: 'Ficha de carrera',
        detalle: 'Por qué para ti, qué se estudia y dónde',
        icono: Icons.menu_book_outlined,
        construir: (_) => const FichaCarreraScreen(),
      ),
    ],
  ),
  Integrante(
    clave: 'aurora',
    nombre: 'Aurora Zhuma',
    rol: 'Líder de IA y datos',
    fondo: SendaColores.lila,
    color: SendaColores.lilaOscuro,
    pantallas: [
      PantallaDemo(
        titulo: 'Sesión con el tutor',
        detalle: 'Chat con Brote',
        icono: Icons.chat_bubble_outline_rounded,
        construir: (_) => const SesionTutorScreen(),
      ),
      PantallaDemo(
        titulo: 'Mini retos',
        detalle: 'Situaciones de un día de trabajo',
        icono: Icons.bolt_rounded,
        construir: (_) => const MiniRetosScreen(),
      ),
    ],
  ),
  Integrante(
    clave: 'steven',
    nombre: 'Steven Chininin',
    rol: 'Líder de backend y seguridad',
    fondo: SendaColores.durazno,
    color: SendaColores.duraznoOscuro,
    pantallas: [
      PantallaDemo(
        titulo: '¿Dónde estudiar?',
        detalle: 'Instituciones con filtros, costo y distancia',
        icono: Icons.place_outlined,
        construir: (_) => const DondeEstudiarScreen(),
      ),
      PantallaDemo(
        titulo: 'Detalle de institución',
        detalle: 'Costo total y viaje en bus',
        icono: Icons.directions_bus_outlined,
        construir: (_) => const DetalleOfertaScreen(),
      ),
    ],
  ),
];
