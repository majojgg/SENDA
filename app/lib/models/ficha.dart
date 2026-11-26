/// Respuesta de GET /carreras/{id}: la ficha de una carrera del top 3.
class FichaCarrera {
  const FichaCarrera({
    required this.id,
    required this.nombre,
    required this.afinidad,
    required this.semestres,
    required this.perfilIdeal,
    required this.porQue,
    required this.queSeEstudia,
    required this.dondeEstudiar,
  });

  final String id;
  final String nombre;
  final int afinidad;
  final int semestres;

  /// Letras RIASEC ideales, por ejemplo «AIS». Nulo si todavía no está definido.
  final String? perfilIdeal;
  final String porQue;
  final List<String> queSeEstudia;
  final List<String> dondeEstudiar;

  factory FichaCarrera.fromJson(Map<String, dynamic> json) => FichaCarrera(
        id: json['id_carrera'] as String,
        nombre: json['nombre'] as String,
        afinidad: json['afinidad'] as int,
        semestres: json['semestres'] as int,
        perfilIdeal: json['perfil_ideal'] as String?,
        porQue: json['por_que'] as String,
        queSeEstudia: (json['que_se_estudia'] as List<dynamic>).cast<String>(),
        dondeEstudiar: (json['donde_estudiar'] as List<dynamic>).cast<String>(),
      );
}
