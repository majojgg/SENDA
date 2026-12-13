import '../l10n/app_localizations.dart';
import '../tema/tema_app.dart';

/// Los seis tipos del modelo RIASEC (Holland, 1997) con los colores del prototipo.
/// El nombre y el adjetivo se traducen desde los ARB (riasecX y adjetivoX).
class TipoRiasec {
  const TipoRiasec(this.letra, this.acento);

  final String letra;

  /// Par de colores (fondo, texto) del tema: `context.acentos.fondo(acento)`.
  final Acento acento;

  String nombre(AppLocalizations t) => switch (letra) {
        'R' => t.riasecR,
        'I' => t.riasecI,
        'A' => t.riasecA,
        'S' => t.riasecS,
        'E' => t.riasecE,
        _ => t.riasecC,
      };

  /// Para frases como «Eres más investigador».
  String adjetivo(AppLocalizations t) => switch (letra) {
        'R' => t.adjetivoR,
        'I' => t.adjetivoI,
        'A' => t.adjetivoA,
        'S' => t.adjetivoS,
        'E' => t.adjetivoE,
        _ => t.adjetivoC,
      };
}

/// Orden del radar: empieza arriba y sigue el sentido del reloj.
const tiposRiasec = <TipoRiasec>[
  TipoRiasec('R', Acento.durazno),
  TipoRiasec('I', Acento.celeste),
  TipoRiasec('A', Acento.lila),
  TipoRiasec('S', Acento.verde),
  TipoRiasec('E', Acento.amarillo),
  TipoRiasec('C', Acento.rosa),
];

TipoRiasec tipoPorLetra(String letra) =>
    tiposRiasec.firstWhere((t) => t.letra == letra, orElse: () => tiposRiasec.first);
