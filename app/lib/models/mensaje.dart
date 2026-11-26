enum RolChat { tutor, estudiante }

class MensajeChat {
  const MensajeChat({
    required this.rol,
    required this.texto,
    this.opciones = const [],
  });

  final RolChat rol;
  final String texto;

  /// Respuestas rápidas que Brote ofrece junto a la pregunta (puede estar vacío).
  final List<String> opciones;

  factory MensajeChat.fromJson(Map<String, dynamic> json) => MensajeChat(
        rol: json['rol'] == 'tutor' ? RolChat.tutor : RolChat.estudiante,
        texto: json['texto'] as String,
        opciones: (json['opciones'] as List<dynamic>? ?? const []).cast<String>(),
      );
}

/// Respuesta de GET /chat/historial: la sesión y lo conversado hasta ahora.
class SesionChat {
  const SesionChat({
    required this.sesion,
    required this.totalSesiones,
    required this.titulo,
    required this.saludo,
    required this.mensajes,
  });

  final int sesion;
  final int totalSesiones;
  final String titulo;
  final String saludo;
  final List<MensajeChat> mensajes;

  factory SesionChat.fromJson(Map<String, dynamic> json) => SesionChat(
        sesion: json['sesion'] as int,
        totalSesiones: json['total_sesiones'] as int,
        titulo: json['titulo'] as String,
        saludo: json['saludo'] as String,
        mensajes: (json['mensajes'] as List<dynamic>)
            .map((e) => MensajeChat.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
