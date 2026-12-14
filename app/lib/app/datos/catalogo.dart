import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/recursos.dart';
import '../../models/oferta.dart';
import '../../models/reto.dart';

/// Texto en los dos idiomas de la app, como viene en assets/datos.
class Bilingue {
  const Bilingue(this.es, this.en);
  final String es;
  final String en;

  String en_(String idioma) => idioma == 'en' ? en : es;

  factory Bilingue.deJson(dynamic j) => Bilingue((j as Map<String, dynamic>)['es'] as String, j['en'] as String);
}

class Opcion {
  const Opcion({required this.id, required this.texto, required this.pesos, this.presupuesto, this.modalidad});
  final String id;
  final Bilingue texto;

  /// Cuánto suma a cada tipo RIASEC.
  final Map<String, int> pesos;

  /// Solo en la sesión 5: colegiatura máxima por semestre y cómo podría estudiar.
  final int? presupuesto;
  final String? modalidad;
}

class Pregunta {
  const Pregunta({required this.id, required this.texto, required this.opciones});
  final String id;
  final Bilingue texto;
  final List<Opcion> opciones;

  Opcion? opcion(String? id) {
    for (final o in opciones) {
      if (o.id == id) return o;
    }
    return null;
  }
}

class Sesion {
  const Sesion({required this.numero, required this.titulo, required this.saludo, required this.preguntas});
  final int numero;
  final Bilingue titulo;
  final Bilingue saludo;
  final List<Pregunta> preguntas;
}

class Carrera {
  const Carrera({
    required this.id,
    required this.nombre,
    required this.codigo,
    required this.semestres,
    required this.nombreEnOfertas,
    required this.temasEs,
    required this.temasEn,
  });

  final String id;
  final Bilingue nombre;

  /// Código Holland de tres letras (provisional, ver carreras.json).
  final String codigo;

  /// Nulo cuando ninguna institución publica la duración.
  final int? semestres;
  final String nombreEnOfertas;
  final List<String> temasEs;
  final List<String> temasEn;

  List<String> temas(String idioma) => idioma == 'en' ? temasEn : temasEs;
}

/// Contenido fijo de la app: sesiones, carreras, mini retos, ofertas y frases de riesgo.
class Catalogo {
  const Catalogo({
    required this.sesiones,
    required this.carreras,
    required this.retosPorIdioma,
    required this.ofertasPorIdioma,
    required this.frasesRiesgo,
  });

  final List<Sesion> sesiones;
  final List<Carrera> carreras;
  final Map<String, List<Reto>> retosPorIdioma;
  final Map<String, List<Oferta>> ofertasPorIdioma;
  final List<String> frasesRiesgo;

  List<Reto> retos(String idioma) => retosPorIdioma[idioma] ?? retosPorIdioma['es']!;

  /// Ofertas donde se estudia la carrera, en el idioma pedido.
  List<Oferta> ofertasDe(Carrera carrera, [String idioma = 'es']) {
    final ids = {
      for (final o in ofertasPorIdioma['es']!)
        if (o.carrera == carrera.nombreEnOfertas) o.id,
    };
    return [
      for (final o in ofertasPorIdioma[idioma] ?? ofertasPorIdioma['es']!)
        if (ids.contains(o.id)) o,
    ];
  }

  static Future<Catalogo> cargar([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<Map<String, dynamic>> leer(String ruta) async =>
        jsonDecode(await b.loadString(ruta)) as Map<String, dynamic>;
    List<Map<String, dynamic>> lista(dynamic j) => (j as List<dynamic>).cast<Map<String, dynamic>>();

    final sesiones = await leer(DatosSenda.sesiones);
    final carreras = await leer(DatosSenda.carreras);
    final riesgo = await leer(DatosSenda.riesgo);
    final retos = <String, List<Reto>>{};
    final ofertas = <String, List<Oferta>>{};
    for (final idioma in ['es', 'en']) {
      final r = await leer(DatosApi.ruta('retos.json', idioma));
      retos[idioma] = [for (final x in lista(r['retos'])) Reto.fromJson(x)];
      final o = await leer(DatosApi.ruta('ofertas.json', idioma));
      ofertas[idioma] = [for (final x in lista(o['ofertas'])) Oferta.fromJson(x)];
    }

    return Catalogo(
      sesiones: [
        for (final s in lista(sesiones['sesiones']))
          Sesion(
            numero: s['sesion'] as int,
            titulo: Bilingue.deJson(s['titulo']),
            saludo: Bilingue.deJson(s['saludo']),
            preguntas: [
              for (final p in lista(s['preguntas']))
                Pregunta(
                  id: p['id'] as String,
                  texto: Bilingue.deJson(p['texto']),
                  opciones: [
                    for (final o in lista(p['opciones']))
                      Opcion(
                        id: o['id'] as String,
                        texto: Bilingue.deJson(o['texto']),
                        pesos: (o['pesos'] as Map<String, dynamic>? ?? const {}).cast<String, int>(),
                        presupuesto: o['presupuesto'] as int?,
                        modalidad: o['modalidad'] as String?,
                      ),
                  ],
                ),
            ],
          ),
      ],
      carreras: [
        for (final c in lista(carreras['carreras']))
          Carrera(
            id: c['id'] as String,
            nombre: Bilingue.deJson(c['nombre']),
            codigo: c['codigo'] as String,
            semestres: c['semestres'] as int?,
            nombreEnOfertas: c['oferta'] as String,
            temasEs: ((c['temas'] as Map<String, dynamic>)['es'] as List<dynamic>).cast<String>(),
            temasEn: ((c['temas'] as Map<String, dynamic>)['en'] as List<dynamic>).cast<String>(),
          ),
      ],
      retosPorIdioma: retos,
      ofertasPorIdioma: ofertas,
      frasesRiesgo: (riesgo['frases'] as List<dynamic>).cast<String>(),
    );
  }
}
