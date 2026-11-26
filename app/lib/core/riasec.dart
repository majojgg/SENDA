import 'package:flutter/material.dart';

import 'tema.dart';

/// Los seis tipos del modelo RIASEC (Holland, 1997) con los colores del prototipo.
class TipoRiasec {
  const TipoRiasec(this.letra, this.nombre, this.adjetivo, this.fondo, this.texto);

  final String letra;
  final String nombre;

  /// Para frases como «Eres más investigador».
  final String adjetivo;
  final Color fondo;
  final Color texto;
}

/// Orden del radar: empieza arriba y sigue el sentido del reloj.
const tiposRiasec = <TipoRiasec>[
  TipoRiasec('R', 'Realista', 'realista', SendaColores.durazno, SendaColores.duraznoOscuro),
  TipoRiasec('I', 'Investigador', 'investigador', SendaColores.celeste, SendaColores.celesteOscuro),
  TipoRiasec('A', 'Artístico', 'artístico', SendaColores.lila, SendaColores.lilaOscuro),
  TipoRiasec('S', 'Social', 'social', SendaColores.verdeSuave, Color(0xFF2F7A3A)),
  TipoRiasec('E', 'Emprendedor', 'emprendedor', SendaColores.amarillo, SendaColores.amarilloOscuro),
  TipoRiasec('C', 'Convencional', 'convencional', SendaColores.rosa, SendaColores.rosaOscuro),
];

TipoRiasec tipoPorLetra(String letra) =>
    tiposRiasec.firstWhere((t) => t.letra == letra, orElse: () => tiposRiasec.first);
