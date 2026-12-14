import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../core/recursos.dart';

/// Modos de la API simulada, para mostrar los estados de cada pantalla.
/// Su texto en el menú sale del ARB (modoNormal, modoLento, modoError, modoVacio).
enum ModoApi { normal, lento, error, vacio }

/// API simulada de Senda para la Fase I.
///
/// Las pantallas llaman con `package:http` a rutas HTTP normales
/// (GET /perfil/{codigo}, GET /chat/historial, POST /chat, GET /ofertas).
/// Aquí un [MockClient] responde con los JSON de assets/api, con retardo
/// artificial y con modos de error y vacío. Cuando exista el backend en
/// Firebase solo se cambia este cliente por `http.Client()` y la URL base.
class ApiSimulada {
  ApiSimulada({
    this.retardo = const Duration(milliseconds: 1200),
    this.retardoLento = const Duration(seconds: 4),
    AssetBundle? bundle,
    this.demo = true,
    Set<String>? guardadas,
    this.alGuardar,
  })  : _bundle = bundle ?? rootBundle,
        _guardadas = guardadas ?? {};

  /// false en la app real: se ocultan el menú del frasco y los modos de demostración.
  final bool demo;

  /// La app real guarda en el teléfono las ofertas marcadas.
  final VoidCallback? alGuardar;

  /// Instancia compartida por las tres pantallas de la demo.
  static final ApiSimulada instancia = ApiSimulada();

  static const baseUrl = 'https://api.senda.example';

  final Duration retardo;
  final Duration retardoLento;
  final AssetBundle _bundle;

  final ValueNotifier<ModoApi> modo = ValueNotifier(ModoApi.normal);

  /// Posición de la próxima pregunta del tutor en la sesión simulada.
  int _siguientePregunta = 0;

  /// Ofertas que el estudiante guardó (en Fase II vivirán en Firestore).
  final Set<String> _guardadas;

  late final http.Client cliente = MockClient(_manejar);

  Future<http.Response> _manejar(http.Request peticion) async {
    final actual = modo.value;
    await Future<void>.delayed(actual == ModoApi.lento ? retardoLento : retardo);

    if (actual == ModoApi.error) {
      throw http.ClientException('Sin conexión', peticion.url);
    }

    // Idioma pedido por la app (Accept-Language). Con «en» se leen los JSON de assets/api/en/.
    _idioma = (peticion.headers['accept-language'] ?? 'es').startsWith('en') ? 'en' : 'es';
    final ruta = peticion.url.path;
    if (peticion.method == 'GET' && ruta.startsWith('/perfil/')) {
      return _perfil(ruta.substring('/perfil/'.length), actual);
    }
    if (peticion.method == 'GET' && ruta == '/chat/historial') {
      return _historial(actual);
    }
    if (peticion.method == 'POST' && ruta == '/chat') {
      return _chat();
    }
    if (peticion.method == 'GET' && ruta == '/ofertas') {
      return _ofertas(peticion.url.queryParameters, actual);
    }
    if (peticion.method == 'POST' && ruta.startsWith('/ofertas/') && ruta.endsWith('/guardada')) {
      final id = ruta.substring('/ofertas/'.length, ruta.length - '/guardada'.length);
      final guardada = (jsonDecode(peticion.body) as Map<String, dynamic>)['guardada'] == true;
      guardada ? _guardadas.add(id) : _guardadas.remove(id);
      alGuardar?.call();
      return _oferta(id, ModoApi.normal);
    }
    if (peticion.method == 'GET' && ruta.startsWith('/ofertas/')) {
      return _oferta(ruta.substring('/ofertas/'.length), actual);
    }
    if (peticion.method == 'GET' && ruta.startsWith('/carreras/')) {
      return _ficha(ruta.substring('/carreras/'.length), actual);
    }
    if (peticion.method == 'GET' && ruta == '/retos') {
      return _retos(actual);
    }
    if (peticion.method == 'POST' && ruta == '/retos/resultado') {
      return _resultadoRetos(peticion.body, (await _leer('retos.json'))['mensaje_resultado'] as String);
    }
    return _json({'error': 'Ruta no encontrada'}, 404);
  }

  String _idioma = 'es';

  Future<Map<String, dynamic>> _leer(String archivo) async {
    return jsonDecode(await _bundle.loadString(DatosApi.ruta(archivo, _idioma))) as Map<String, dynamic>;
  }

  Future<http.Response> _perfil(String codigo, ModoApi actual) async {
    if (actual == ModoApi.vacio) {
      return _json({
        'codigo': codigo,
        'sesiones_completadas': 0,
        'total_sesiones': 5,
        'preliminar': true,
        'perfil_dominante': null,
        'puntajes': null,
        'top3': <dynamic>[],
      });
    }
    final datos = await _leer('perfil.json');
    datos['codigo'] = codigo;
    return _json(datos);
  }

  Future<http.Response> _historial(ModoApi actual) async {
    final datos = await _leer('chat_sesion4.json');
    if (actual == ModoApi.vacio) {
      _siguientePregunta = 0;
      datos['mensajes'] = <dynamic>[];
    } else {
      // El historial normal ya incluye las dos primeras preguntas.
      _siguientePregunta = 2;
    }
    datos.remove('siguientes');
    return _json(datos);
  }

  Future<http.Response> _chat() async {
    final datos = await _leer('chat_sesion4.json');
    final siguientes = datos['siguientes'] as List<dynamic>;
    final indice = _siguientePregunta.clamp(0, siguientes.length - 1);
    _siguientePregunta++;
    return _json(siguientes[indice] as Map<String, dynamic>);
  }

  Future<http.Response> _ofertas(Map<String, String> consulta, ModoApi actual) async {
    final datos = await _leer('ofertas.json');
    // Lista de carreras para el filtro, en el idioma pedido (antes estaba escrita en el widget).
    final carrerasFiltro = datos['carreras_filtro'] as List<dynamic>;
    if (actual == ModoApi.vacio) return _json({'total': 0, 'ofertas': <dynamic>[], 'carreras_filtro': carrerasFiltro});

    var ofertas = (datos['ofertas'] as List<dynamic>).cast<Map<String, dynamic>>();

    final carrera = consulta['carrera'];
    final tipo = consulta['tipo'];
    final modalidad = consulta['modalidad'];
    final presupuesto = double.tryParse(consulta['presupuesto'] ?? '');

    ofertas = ofertas.where((o) {
      if (carrera != null && o['carrera'] != carrera) return false;
      if (tipo != null && o['tipo'] != tipo) return false;
      if (modalidad != null && !((o['modalidad'] as String?)?.contains(modalidad) ?? false)) return false;
      // Las ofertas sin costo publicado se conservan: la app las muestra como «consultar».
      final costo = o['costo_semestre_usd'] as num?;
      if (presupuesto != null && costo != null && costo > presupuesto) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        final da = a['distancia_km'] as num?;
        final db = b['distancia_km'] as num?;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    for (final o in ofertas) {
      o['guardada'] = _guardadas.contains(o['id_oferta']);
    }

    return _json({'total': ofertas.length, 'ofertas': ofertas, 'carreras_filtro': carrerasFiltro});
  }

  Future<http.Response> _oferta(String id, ModoApi actual) async {
    if (actual == ModoApi.vacio) return _json({'error': 'Oferta no encontrada'}, 404);
    final datos = await _leer('ofertas.json');
    for (final o in (datos['ofertas'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      if (o['id_oferta'] == id) return _json(o..['guardada'] = _guardadas.contains(id));
    }
    return _json({'error': 'Oferta no encontrada'}, 404);
  }

  Future<http.Response> _ficha(String id, ModoApi actual) async {
    if (actual == ModoApi.vacio) return _json({'error': 'Ficha no disponible'}, 404);
    final fichas = await _leer('fichas.json');
    final ficha = fichas[id];
    if (ficha == null) return _json({'error': 'Ficha no disponible'}, 404);
    return _json(ficha as Map<String, dynamic>);
  }

  Future<http.Response> _retos(ModoApi actual) async {
    if (actual == ModoApi.vacio) return _json({'sesion': 5, 'retos': <dynamic>[]});
    return _json(await _leer('retos.json'));
  }

  /// Suma las letras elegidas y devuelve el tipo que más se repitió.
  http.Response _resultadoRetos(String cuerpo, String mensaje) {
    const orden = ['R', 'I', 'A', 'S', 'E', 'C'];
    final letras = ((jsonDecode(cuerpo) as Map<String, dynamic>)['respuestas'] as List<dynamic>).cast<String>();
    final conteo = {for (final l in orden) l: letras.where((x) => x == l).length};
    final dominante = orden.reduce((a, b) => conteo[b]! > conteo[a]! ? b : a);
    return _json({
      'conteo': conteo,
      'dominante': dominante,
      'mensaje': mensaje,
    });
  }

  http.Response _json(Object cuerpo, [int estado = 200]) => http.Response.bytes(
        utf8.encode(jsonEncode(cuerpo)),
        estado,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
}
