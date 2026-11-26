/// Una carrera del top 3 con su afinidad (0–100) y la explicación de Brote.
class CarreraRecomendada {
  const CarreraRecomendada({
    required this.id,
    required this.nombre,
    required this.semestres,
    required this.afinidad,
    required this.explicacion,
  });

  final String id;
  final String nombre;
  final int semestres;
  final int afinidad;
  final String explicacion;

  factory CarreraRecomendada.fromJson(Map<String, dynamic> json) => CarreraRecomendada(
        id: json['id_carrera'] as String,
        nombre: json['nombre'] as String,
        semestres: json['semestres'] as int,
        afinidad: json['afinidad'] as int,
        explicacion: json['explicacion'] as String,
      );
}

/// Respuesta de GET /perfil/{codigo}: los 6 puntajes RIASEC y el top 3.
class PerfilRiasec {
  const PerfilRiasec({
    required this.codigo,
    required this.sesionesCompletadas,
    required this.totalSesiones,
    required this.preliminar,
    required this.puntajes,
    required this.dominante,
    required this.top3,
  });

  final String codigo;
  final int sesionesCompletadas;
  final int totalSesiones;
  final bool preliminar;

  /// Letra (R, I, A, S, E, C) → puntaje de 0 a 100. Nulo si aún no hay sesiones.
  final Map<String, double>? puntajes;
  final String? dominante;
  final List<CarreraRecomendada> top3;

  /// Sin puntajes o sin carreras: el estudiante todavía no completa una sesión.
  bool get estaVacio => puntajes == null || top3.isEmpty;

  factory PerfilRiasec.fromJson(Map<String, dynamic> json) {
    final crudos = json['puntajes'] as Map<String, dynamic>?;
    return PerfilRiasec(
      codigo: json['codigo'] as String,
      sesionesCompletadas: json['sesiones_completadas'] as int,
      totalSesiones: json['total_sesiones'] as int,
      preliminar: json['preliminar'] as bool? ?? true,
      puntajes: crudos?.map((k, v) => MapEntry(k, (v as num).toDouble())),
      dominante: json['perfil_dominante'] as String?,
      top3: (json['top3'] as List<dynamic>)
          .map((e) => CarreraRecomendada.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
