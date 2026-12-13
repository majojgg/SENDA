import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../tema/tema_app.dart';
import '../models/oferta.dart';
import 'aurora/mini_retos_screen.dart';
import 'aurora/sesion_tutor_screen.dart';
import 'maria/ficha_carrera_screen.dart';
import 'maria/mis_carreras_screen.dart';
import 'steven/detalle_oferta_screen.dart';
import 'steven/donde_estudiar_screen.dart';

/// Texto que depende del idioma: se pide al ARB con el contexto.
typedef TextoIdioma = String Function(AppLocalizations t);

/// Una pantalla de la demo de la Fase I.
class PantallaDemo {
  const PantallaDemo({
    required this.titulo,
    required this.detalle,
    required this.icono,
    required this.construir,
  });

  final TextoIdioma titulo;
  final TextoIdioma detalle;
  final IconData icono;
  final WidgetBuilder construir;
}

/// Un integrante del equipo con sus dos pantallas.
class Integrante {
  const Integrante({
    required this.clave,
    required this.nombre,
    required this.rol,
    required this.acento,
    required this.pantallas,
  });

  /// Se usa en `--dart-define=PANTALLA=<clave>`.
  final String clave;
  /// Nombre propio: no se traduce.
  final String nombre;
  final TextoIdioma rol;
  /// Color del integrante en el tema (par fondo/texto de [SendaAcentos]).
  final Acento acento;
  final List<PantallaDemo> pantallas;
}

/// Cada integrante, con sus dos pantallas. Las carpetas de lib/screens/ siguen este mismo orden.
final integrantes = <Integrante>[
  Integrante(
    clave: 'maria',
    nombre: 'María Guanca',
    rol: (t) => t.rolMaria,
    acento: Acento.celeste,
    pantallas: [
      PantallaDemo(
        titulo: (t) => t.misCarrerasTitulo,
        detalle: (t) => t.misCarrerasDetalle,
        icono: Icons.school_outlined,
        construir: (_) => const MisCarrerasScreen(),
      ),
      PantallaDemo(
        titulo: (t) => t.fichaTitulo,
        detalle: (t) => t.fichaDetalle,
        icono: Icons.menu_book_outlined,
        construir: (_) => const FichaCarreraScreen(),
      ),
    ],
  ),
  Integrante(
    clave: 'aurora',
    nombre: 'Aurora Zhuma',
    rol: (t) => t.rolAurora,
    acento: Acento.lila,
    pantallas: [
      PantallaDemo(
        titulo: (t) => t.sesionTutorTitulo,
        detalle: (t) => t.sesionTutorDetalle,
        icono: Icons.chat_bubble_outline_rounded,
        construir: (_) => const SesionTutorScreen(),
      ),
      PantallaDemo(
        titulo: (t) => t.miniRetosTitulo,
        detalle: (t) => t.miniRetosDetalle,
        icono: Icons.bolt_rounded,
        construir: (_) => const MiniRetosScreen(),
      ),
    ],
  ),
  Integrante(
    clave: 'steven',
    nombre: 'Steven Chininin',
    rol: (t) => t.rolSteven,
    acento: Acento.durazno,
    pantallas: [
      PantallaDemo(
        titulo: (t) => t.dondeEstudiarTitulo,
        detalle: (t) => t.dondeEstudiarDetalle,
        icono: Icons.place_outlined,
        construir: (_) => const DondeEstudiarScreen(),
      ),
      PantallaDemo(
        titulo: (t) => t.detalleTitulo,
        detalle: (t) => t.detalleDetalle,
        icono: Icons.directions_bus_outlined,
        construir: (_) => const DetalleOfertaScreen(oferta: ofertaEjemplo),
      ),
    ],
  ),
];

/// Oferta de ejemplo para abrir el detalle directo (`steven2`); la pantalla la refresca con GET /ofertas/OF-006.
const ofertaEjemplo = Oferta(
  id: 'OF-006',
  institucion: 'UIDE · Loja',
  tipo: 'particular',
  carrera: 'Psicología Clínica',
  modalidad: 'Presencial',
  duracionSemestres: 8,
  costoSemestre: 1851.39,
  ciudad: 'Loja',
  distanciaKm: 85,
  tiempoBusMin: 110,
  busCostoMin: 3,
  busCostoMax: 11,
  descuentoPaltas: null,
  nota: null,
  fuente: 'UIDE (2026)',
  fechaConsulta: '2026-11',
);
