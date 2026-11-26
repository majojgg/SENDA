import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/mensaje.dart';
import '../models/oferta.dart';
import '../models/perfil.dart';
import 'api_simulada.dart';

/// Error de red o de servidor, con un mensaje listo para mostrar al estudiante.
class ApiException implements Exception {
  const ApiException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Cliente HTTP común: arma la URL, convierte fallos en [ApiException] y decodifica el JSON.
class ClienteApi {
  ClienteApi({http.Client? cliente, this.baseUrl = ApiSimulada.baseUrl})
      : _cliente = cliente ?? ApiSimulada.instancia.cliente;

  final http.Client _cliente;
  final String baseUrl;

  Uri _uri(String ruta, [Map<String, String>? consulta]) =>
      Uri.parse(baseUrl).replace(path: ruta, queryParameters: consulta);

  Future<Map<String, dynamic>> get(String ruta, {Map<String, String>? consulta}) =>
      _ejecutar(() => _cliente.get(_uri(ruta, consulta)));

  Future<Map<String, dynamic>> post(String ruta, Map<String, dynamic> cuerpo) =>
      _ejecutar(() => _cliente.post(
            _uri(ruta),
            headers: {'content-type': 'application/json; charset=utf-8'},
            body: jsonEncode(cuerpo),
          ));

  Future<Map<String, dynamic>> _ejecutar(Future<http.Response> Function() llamada) async {
    try {
      final respuesta = await llamada().timeout(const Duration(seconds: 15));
      if (respuesta.statusCode != 200) {
        throw ApiException('El servidor respondió con el código ${respuesta.statusCode}.');
      }
      return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
    } on http.ClientException {
      throw const ApiException('Sin conexión');
    } on TimeoutException {
      throw const ApiException('La conexión tardó demasiado');
    } on FormatException {
      throw const ApiException('La respuesta del servidor no se entendió');
    }
  }
}

/// GET /perfil/{codigo}
class PerfilService {
  PerfilService([ClienteApi? api]) : _api = api ?? ClienteApi();
  final ClienteApi _api;

  Future<PerfilRiasec> obtenerPerfil(String codigo) async =>
      PerfilRiasec.fromJson(await _api.get('/perfil/$codigo'));
}

/// GET /chat/historial y POST /chat
class ChatService {
  ChatService([ClienteApi? api]) : _api = api ?? ClienteApi();
  final ClienteApi _api;

  Future<SesionChat> historial(String codigo, int sesion) async =>
      SesionChat.fromJson(await _api.get(
        '/chat/historial',
        consulta: {'codigo': codigo, 'sesion': '$sesion'},
      ));

  /// Envía la respuesta del estudiante y devuelve la siguiente pregunta de Brote.
  Future<MensajeChat> enviar(String codigo, int sesion, String mensaje) async {
    final json = await _api.post('/chat', {
      'codigo': codigo,
      'sesion': sesion,
      'mensaje': mensaje,
    });
    return MensajeChat(
      rol: RolChat.tutor,
      texto: json['pregunta'] as String,
      opciones: (json['opciones'] as List<dynamic>? ?? const []).cast<String>(),
    );
  }
}

/// GET /ofertas?carrera=…&presupuesto=…
class OfertasService {
  OfertasService([ClienteApi? api]) : _api = api ?? ClienteApi();
  final ClienteApi _api;

  Future<List<Oferta>> listar(FiltroOfertas filtro) async {
    final json = await _api.get('/ofertas', consulta: filtro.toQuery());
    return (json['ofertas'] as List<dynamic>)
        .map((e) => Oferta.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
