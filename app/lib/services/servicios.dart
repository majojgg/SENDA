import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ficha.dart';
import '../models/mensaje.dart';
import '../models/oferta.dart';
import '../models/perfil.dart';
import '../models/reto.dart';
import '../l10n/app_localizations.dart';
import 'api_simulada.dart';

/// Qué falló al llamar a la API. El texto para el estudiante sale del ARB del idioma activo.
enum FalloApi { sinConexion, tiempoAgotado, respuestaIlegible, servidor, noEncontrado }

/// Error de red o de servidor. [mensaje] da el texto traducido para mostrar al estudiante.
class ApiException implements Exception {
  const ApiException(this.fallo, [this.codigo]);
  final FalloApi fallo;

  /// Código HTTP cuando el fallo es del servidor.
  final int? codigo;

  String mensaje(AppLocalizations t) => switch (fallo) {
        FalloApi.sinConexion => t.errorSinConexion,
        FalloApi.tiempoAgotado => t.errorTiempo,
        FalloApi.respuestaIlegible => t.errorFormato,
        FalloApi.servidor => t.errorServidor(codigo ?? 0),
        FalloApi.noEncontrado => t.errorNoEncontrado,
      };

  @override
  String toString() => 'ApiException($fallo, $codigo)';
}

/// El servidor respondió 404: lo pedido no existe (la pantalla muestra su estado vacío).
class RecursoNoEncontrado extends ApiException {
  const RecursoNoEncontrado() : super(FalloApi.noEncontrado);
}

/// Cliente HTTP común: arma la URL, convierte fallos en [ApiException] y decodifica el JSON.
/// URL del backend real. Si se corre con `--dart-define=API_URL=https://...` la app usa
/// `http` de verdad contra esa URL; si no, usa la API simulada (JSON en assets/api).
const _urlReal = String.fromEnvironment('API_URL');

class ClienteApi {
  ClienteApi({http.Client? cliente, String? baseUrl})
      : baseUrl = baseUrl ?? (_urlReal.isEmpty ? ApiSimulada.baseUrl : _urlReal),
        _cliente = cliente ?? (_urlReal.isEmpty ? ApiSimulada.instancia.cliente : http.Client());

  final http.Client _cliente;
  final String baseUrl;

  /// Idioma activo de la app («es» o «en»). Lo actualiza MaterialApp.builder en main.dart
  /// y viaja en la cabecera Accept-Language para que la API responda en ese idioma.
  static String idioma = 'es';

  Map<String, String> get _cabeceras => {'accept-language': idioma};

  Uri _uri(String ruta, [Map<String, String>? consulta]) =>
      Uri.parse(baseUrl).replace(path: ruta, queryParameters: consulta);

  Future<Map<String, dynamic>> get(String ruta, {Map<String, String>? consulta}) =>
      _ejecutar(() => _cliente.get(_uri(ruta, consulta), headers: _cabeceras));

  Future<Map<String, dynamic>> post(String ruta, Map<String, dynamic> cuerpo) =>
      _ejecutar(() => _cliente.post(
            _uri(ruta),
            headers: {..._cabeceras, 'content-type': 'application/json; charset=utf-8'},
            body: jsonEncode(cuerpo),
          ));

  Future<Map<String, dynamic>> _ejecutar(Future<http.Response> Function() llamada) async {
    try {
      final respuesta = await llamada().timeout(const Duration(seconds: 15));
      if (respuesta.statusCode == 404) throw const RecursoNoEncontrado();
      if (respuesta.statusCode != 200) {
        throw ApiException(FalloApi.servidor, respuesta.statusCode);
      }
      return jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map<String, dynamic>;
    } on http.ClientException {
      throw const ApiException(FalloApi.sinConexion);
    } on TimeoutException {
      throw const ApiException(FalloApi.tiempoAgotado);
    } on FormatException {
      throw const ApiException(FalloApi.respuestaIlegible);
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

  /// Carreras del filtro, en el idioma de la última respuesta (vienen de la API, no del widget).
  List<String> carrerasFiltro = const [];

  Future<List<Oferta>> listar(FiltroOfertas filtro) async {
    final json = await _api.get('/ofertas', consulta: filtro.toQuery());
    carrerasFiltro = (json['carreras_filtro'] as List<dynamic>? ?? const []).cast<String>();
    return (json['ofertas'] as List<dynamic>)
        .map((e) => Oferta.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /ofertas/{id}: una sola oferta, con costo del bus. Lanza [RecursoNoEncontrado] si no existe.
  Future<Oferta> detalle(String id) async => Oferta.fromJson(await _api.get('/ofertas/$id'));

  /// POST /ofertas/{id}/guardada: marca o desmarca la oferta como opción del estudiante.
  Future<Oferta> guardar(String id, bool guardada) async =>
      Oferta.fromJson(await _api.post('/ofertas/$id/guardada', {'guardada': guardada}));
}

/// GET /carreras/{id}
class FichaService {
  FichaService([ClienteApi? api]) : _api = api ?? ClienteApi();
  final ClienteApi _api;

  Future<FichaCarrera> obtener(String id) async => FichaCarrera.fromJson(await _api.get('/carreras/$id'));
}

/// GET /retos y POST /retos/resultado
class RetosService {
  RetosService([ClienteApi? api]) : _api = api ?? ClienteApi();
  final ClienteApi _api;

  Future<List<Reto>> listar() async {
    final json = await _api.get('/retos');
    return (json['retos'] as List<dynamic>).map((e) => Reto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ResultadoRetos> enviar(String codigo, List<String> letras) async =>
      ResultadoRetos.fromJson(await _api.post('/retos/resultado', {'codigo': codigo, 'respuestas': letras}));
}
