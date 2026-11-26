/// Una opción de un mini reto; `letra` es el tipo RIASEC que refleja.
class OpcionReto {
  const OpcionReto({required this.texto, required this.letra});
  final String texto;
  final String letra;

  factory OpcionReto.fromJson(Map<String, dynamic> json) =>
      OpcionReto(texto: json['texto'] as String, letra: json['letra'] as String);
}

/// Situación corta de un día de trabajo (sesión 5, «Mini retos de profesiones»).
class Reto {
  const Reto({required this.id, required this.enunciado, required this.opciones});
  final String id;
  final String enunciado;
  final List<OpcionReto> opciones;

  factory Reto.fromJson(Map<String, dynamic> json) => Reto(
        id: json['id'] as String,
        enunciado: json['enunciado'] as String,
        opciones: (json['opciones'] as List<dynamic>)
            .map((e) => OpcionReto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Respuesta de POST /retos/resultado.
class ResultadoRetos {
  const ResultadoRetos({required this.conteo, required this.dominante, required this.mensaje});

  /// Letra RIASEC → cuántas veces la eligió.
  final Map<String, int> conteo;
  final String dominante;
  final String mensaje;

  factory ResultadoRetos.fromJson(Map<String, dynamic> json) => ResultadoRetos(
        conteo: (json['conteo'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int)),
        dominante: json['dominante'] as String,
        mensaje: json['mensaje'] as String,
      );
}
