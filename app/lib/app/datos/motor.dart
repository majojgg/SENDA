import 'dart:math' as math;

import 'almacen.dart';
import 'catalogo.dart';

/// Cálculos de Senda en el teléfono (modo guiado, sin IA).
const letrasRiasec = ['R', 'I', 'A', 'S', 'E', 'C'];

class Recomendacion {
  const Recomendacion(this.carrera, this.afinidad, this.alAlcance);
  final Carrera carrera;

  /// 0 a 100.
  final int afinidad;

  /// Hay al menos una oferta que encaja con el presupuesto y la modalidad.
  final bool alAlcance;
}

class Motor {
  const Motor(this.catalogo, this.datos);

  final Catalogo catalogo;
  final Almacen datos;

  bool sesionTerminada(int numero) =>
      catalogo.sesiones[numero - 1].preguntas.every((p) => datos.respuestas.containsKey(p.id));

  int get sesionesTerminadas => catalogo.sesiones.where((s) => sesionTerminada(s.numero)).length;

  /// Primera sesión sin terminar; null si ya están las cinco.
  int? get sesionActual {
    for (final s in catalogo.sesiones) {
      if (!sesionTerminada(s.numero)) return s.numero;
    }
    return null;
  }

  Pregunta? siguientePregunta(int numero) {
    for (final p in catalogo.sesiones[numero - 1].preguntas) {
      if (!datos.respuestas.containsKey(p.id)) return p;
    }
    return null;
  }

  int respondidas(int numero) =>
      catalogo.sesiones[numero - 1].preguntas.where((p) => datos.respuestas.containsKey(p.id)).length;

  /// 5 XP por respuesta o reto y 50 por sesión terminada.
  int get xp => (datos.respuestas.length + datos.retos.length) * 5 + sesionesTerminadas * 50;

  /// Puntaje de 0 a 100 por tipo: lo elegido sobre lo máximo que se pudo elegir.
  /// Null mientras no haya ninguna respuesta que puntúe.
  Map<String, double>? get puntajes {
    final suma = {for (final l in letrasRiasec) l: 0};
    final maximo = {for (final l in letrasRiasec) l: 0};
    for (final s in catalogo.sesiones) {
      for (final p in s.preguntas) {
        final elegida = p.opcion(datos.respuestas[p.id]);
        if (elegida == null) continue;
        for (final l in letrasRiasec) {
          suma[l] = suma[l]! + (elegida.pesos[l] ?? 0);
          maximo[l] = maximo[l]! + p.opciones.map((o) => o.pesos[l] ?? 0).reduce(math.max);
        }
      }
    }
    for (final reto in catalogo.retos('es')) {
      final letra = datos.retos[reto.id];
      if (letra == null) continue;
      for (final o in reto.opciones) {
        maximo[o.letra] = maximo[o.letra]! + 2;
      }
      suma[letra] = suma[letra]! + 2;
    }
    if (suma.values.every((v) => v == 0)) return null;
    return {for (final l in letrasRiasec) l: maximo[l] == 0 ? 0.0 : suma[l]! * 100 / maximo[l]!};
  }

  /// Los tipos de mayor a menor puntaje.
  List<String> get ordenados {
    final p = puntajes;
    if (p == null) return const [];
    return [...letrasRiasec]..sort((a, b) {
      final c = p[b]!.compareTo(p[a]!);
      return c != 0 ? c : letrasRiasec.indexOf(a).compareTo(letrasRiasec.indexOf(b));
    });
  }

  /// Vector ideal de una carrera a partir de su código de tres letras.
  static Map<String, double> vector(String codigo) => {
    for (final l in letrasRiasec)
      l: switch (codigo.indexOf(l)) {
        0 => 1.0,
        1 => 0.7,
        2 => 0.45,
        _ => 0.1,
      },
  };

  /// Similitud de coseno de los vectores centrados en su media, llevada a 0–100.
  /// Sin centrar, todos los puntajes positivos darían afinidades casi iguales.
  static int afinidad(Map<String, double> perfil, String codigo) {
    final ideal = vector(codigo);
    final ma = perfil.values.reduce((a, b) => a + b) / 6;
    final mb = ideal.values.reduce((a, b) => a + b) / 6;
    var punto = 0.0, na = 0.0, nb = 0.0;
    for (final l in letrasRiasec) {
      final a = perfil[l]! - ma, b = ideal[l]! - mb;
      punto += a * b;
      na += a * a;
      nb += b * b;
    }
    if (na == 0 || nb == 0) return 50;
    return ((punto / math.sqrt(na * nb) + 1) * 50).round().clamp(0, 100);
  }

  Opcion? _eleccion(bool Function(Opcion) tiene) {
    for (final p in catalogo.sesiones[4].preguntas) {
      final o = p.opcion(datos.respuestas[p.id]);
      if (o != null && tiene(o)) return o;
    }
    return null;
  }

  int? get presupuesto => _eleccion((o) => o.presupuesto != null)?.presupuesto;
  bool get prefiereEnLinea => _eleccion((o) => o.modalidad != null)?.modalidad == 'linea';

  bool _alAlcance(Carrera carrera) => catalogo.ofertasDe(carrera).any((o) {
    final maximo = presupuesto;
    final costo = o.costoSemestre;
    // Un costo sin publicar no descarta la oferta: se muestra como «consultar».
    if (maximo != null && costo != null && costo > maximo) return false;
    if (prefiereEnLinea && !(o.modalidad?.contains('En línea') ?? true)) return false;
    return true;
  });

  /// Las tres carreras más afines; primero las que están al alcance.
  /// Vacío hasta terminar la primera sesión.
  List<Recomendacion> get top3 {
    final p = puntajes;
    if (p == null || sesionesTerminadas == 0) return const [];
    final todas = [for (final c in catalogo.carreras) Recomendacion(c, afinidad(p, c.codigo), _alAlcance(c))]
      ..sort((a, b) {
        if (a.alAlcance != b.alAlcance) return a.alAlcance ? -1 : 1;
        return b.afinidad.compareTo(a.afinidad);
      });
    return todas.take(3).toList()..sort((a, b) => b.afinidad.compareTo(a.afinidad));
  }

  /// Letras de la carrera (las dos primeras) que además están entre las tres más altas
  /// del estudiante. Solo de estas se puede decir «tu lado…».
  List<String> coincidencias(Carrera carrera) {
    final p = puntajes;
    if (p == null) return const [];
    final fuertes = ordenados.take(3).where((l) => p[l]! > 0).toSet();
    return carrera.codigo.substring(0, 2).split('').where(fuertes.contains).toList();
  }

  /// La respuesta del estudiante que más pesa en la primera letra en que coinciden.
  ({int sesion, Opcion opcion})? respuestaQueExplica(Carrera carrera) {
    for (final letra in coincidencias(carrera)) {
      ({int sesion, Opcion opcion})? mejor;
      for (final s in catalogo.sesiones) {
        for (final p in s.preguntas) {
          final o = p.opcion(datos.respuestas[p.id]);
          if (o == null || (o.pesos[letra] ?? 0) == 0) continue;
          if (mejor == null || o.pesos[letra]! > (mejor.opcion.pesos[letra] ?? 0)) {
            mejor = (sesion: s.numero, opcion: o);
          }
        }
      }
      if (mejor != null) return mejor;
    }
    return null;
  }

  /// Coincidencia de texto con las frases de riesgo, sin tildes ni mayúsculas.
  bool esRiesgo(String texto) {
    final limpio = normalizar(texto);
    return catalogo.frasesRiesgo.any((f) => limpio.contains(normalizar(f)));
  }

  static String normalizar(String texto) {
    const con = 'áéíóúüñ’';
    const sin = "aeiouun'";
    var t = texto.toLowerCase();
    for (var i = 0; i < con.length; i++) {
      t = t.replaceAll(con[i], sin[i]);
    }
    return t.replaceAll(RegExp(r'\s+'), ' ');
  }
}
