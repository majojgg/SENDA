import '../tema/tema_app.dart';

/// Los seis tipos del modelo RIASEC (Holland, 1997) con los colores del prototipo.
class TipoRiasec {
  const TipoRiasec(this.letra, this.nombre, this.adjetivo, this.acento);

  final String letra;
  final String nombre;

  /// Para frases como «Eres más investigador».
  final String adjetivo;
  /// Par de colores (fondo, texto) del tema: `context.acentos.fondo(acento)`.
  final Acento acento;
}

/// Orden del radar: empieza arriba y sigue el sentido del reloj.
const tiposRiasec = <TipoRiasec>[
  TipoRiasec('R', 'Realista', 'realista', Acento.durazno),
  TipoRiasec('I', 'Investigador', 'investigador', Acento.celeste),
  TipoRiasec('A', 'Artístico', 'artístico', Acento.lila),
  TipoRiasec('S', 'Social', 'social', Acento.verde),
  TipoRiasec('E', 'Emprendedor', 'emprendedor', Acento.amarillo),
  TipoRiasec('C', 'Convencional', 'convencional', Acento.rosa),
];

TipoRiasec tipoPorLetra(String letra) =>
    tiposRiasec.firstWhere((t) => t.letra == letra, orElse: () => tiposRiasec.first);
