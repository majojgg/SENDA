import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Algo que el estudiante escribió con sus palabras durante una sesión.
class Comentario {
  const Comentario({required this.sesion, required this.pregunta, required this.texto, required this.apoyo});

  final int sesion;

  /// Pregunta que estaba abierta cuando lo escribió.
  final String pregunta;
  final String texto;

  /// El texto coincidió con una frase de riesgo: se muestra la derivación al DECE.
  final bool apoyo;

  Map<String, dynamic> aJson() => {'sesion': sesion, 'pregunta': pregunta, 'texto': texto, 'apoyo': apoyo};

  factory Comentario.deJson(Map<String, dynamic> j) => Comentario(
    sesion: j['sesion'] as int,
    pregunta: j['pregunta'] as String,
    texto: j['texto'] as String,
    apoyo: j['apoyo'] as bool,
  );
}

/// Todo lo que la app sabe del estudiante. Vive solo en este teléfono.
///
/// Fase II: esta clase es el punto donde entran Firebase Authentication y Firestore.
class Almacen extends ChangeNotifier {
  Almacen._(this._prefs);

  static const _clave = 'senda_v1';
  static const _rondas = 12000;

  final SharedPreferences _prefs;

  String? nombre;
  String? correo;
  String? _sal;
  String? _hash;

  /// Código anónimo del estudiante (EST-0000).
  String codigo = '';
  bool mayorDeEdad = false;
  bool autorizaRepresentante = false;
  bool dentro = false;

  /// Id de pregunta → id de la opción elegida.
  final Map<String, String> respuestas = {};

  /// Id de mini reto → letra RIASEC elegida.
  final Map<String, String> retos = {};
  final List<Comentario> comentarios = [];
  final Set<String> ofertasGuardadas = {};

  /// Días (aaaa-mm-dd) en los que respondió algo: forman la racha.
  final Set<String> dias = {};
  String? idioma;

  bool get hayCuenta => correo != null;

  static Future<Almacen> abrir() async {
    final almacen = Almacen._(await SharedPreferences.getInstance());
    almacen._leer();
    return almacen;
  }

  void _leer() {
    final texto = _prefs.getString(_clave);
    if (texto == null) return;
    final j = jsonDecode(texto) as Map<String, dynamic>;
    nombre = j['nombre'] as String?;
    correo = j['correo'] as String?;
    _sal = j['sal'] as String?;
    _hash = j['hash'] as String?;
    codigo = j['codigo'] as String? ?? '';
    mayorDeEdad = j['mayorDeEdad'] as bool? ?? false;
    autorizaRepresentante = j['representante'] as bool? ?? false;
    dentro = j['dentro'] as bool? ?? false;
    idioma = j['idioma'] as String?;
    respuestas.addAll((j['respuestas'] as Map<String, dynamic>? ?? {}).cast<String, String>());
    retos.addAll((j['retos'] as Map<String, dynamic>? ?? {}).cast<String, String>());
    comentarios.addAll(
      (j['comentarios'] as List<dynamic>? ?? []).map((e) => Comentario.deJson(e as Map<String, dynamic>)),
    );
    ofertasGuardadas.addAll((j['guardadas'] as List<dynamic>? ?? []).cast<String>());
    dias.addAll((j['dias'] as List<dynamic>? ?? []).cast<String>());
  }

  /// Escribe en el teléfono y avisa a las pantallas.
  Future<void> guardar() async {
    notifyListeners();
    await _prefs.setString(
      _clave,
      jsonEncode({
        'nombre': nombre,
        'correo': correo,
        'sal': _sal,
        'hash': _hash,
        'codigo': codigo,
        'mayorDeEdad': mayorDeEdad,
        'representante': autorizaRepresentante,
        'dentro': dentro,
        'idioma': idioma,
        'respuestas': respuestas,
        'retos': retos,
        'comentarios': [for (final c in comentarios) c.aJson()],
        'guardadas': ofertasGuardadas.toList(),
        'dias': dias.toList(),
      }),
    );
  }

  Future<void> crearCuenta({
    required String nombre,
    required String correo,
    required String contrasena,
    required bool mayorDeEdad,
    required bool autorizaRepresentante,
  }) async {
    assert(mayorDeEdad || autorizaRepresentante);
    final azar = Random.secure();
    this.nombre = nombre.trim();
    this.correo = correo.trim().toLowerCase();
    _sal = base64Encode(List.generate(16, (_) => azar.nextInt(256)));
    _hash = _derivar(contrasena, _sal!);
    codigo = 'EST-${1000 + azar.nextInt(9000)}';
    this.mayorDeEdad = mayorDeEdad;
    this.autorizaRepresentante = autorizaRepresentante;
    dentro = true;
    await guardar();
  }

  /// Devuelve false si el correo o la contraseña no coinciden.
  Future<bool> entrar(String correo, String contrasena) async {
    if (!hayCuenta || correo.trim().toLowerCase() != this.correo) return false;
    if (_derivar(contrasena, _sal!) != _hash) return false;
    dentro = true;
    await guardar();
    return true;
  }

  Future<void> salir() async {
    dentro = false;
    await guardar();
  }

  /// Borra la cuenta y todas las respuestas de este teléfono.
  Future<void> borrarTodo() async {
    nombre = correo = _sal = _hash = null;
    codigo = '';
    mayorDeEdad = autorizaRepresentante = dentro = false;
    respuestas.clear();
    retos.clear();
    comentarios.clear();
    ofertasGuardadas.clear();
    dias.clear();
    await _prefs.remove(_clave);
    notifyListeners();
  }

  void marcarHoy([DateTime? hoy]) => dias.add(_dia(hoy ?? DateTime.now()));

  /// Días seguidos con actividad, contando hasta hoy (o hasta ayer).
  int racha([DateTime? hoy]) {
    var fecha = hoy ?? DateTime.now();
    if (!dias.contains(_dia(fecha))) fecha = DateTime(fecha.year, fecha.month, fecha.day - 1);
    var total = 0;
    while (dias.contains(_dia(fecha))) {
      total++;
      fecha = DateTime(fecha.year, fecha.month, fecha.day - 1);
    }
    return total;
  }

  static String _dia(DateTime f) => f.toIso8601String().substring(0, 10);

  /// PBKDF2-HMAC-SHA256 (un bloque): la contraseña nunca se guarda en claro.
  static String _derivar(String contrasena, String sal) {
    final hmac = Hmac(sha256, utf8.encode(contrasena));
    var u = hmac.convert([...base64Decode(sal), 0, 0, 0, 1]).bytes;
    final salida = List<int>.of(u);
    for (var i = 1; i < _rondas; i++) {
      u = hmac.convert(u).bytes;
      for (var k = 0; k < salida.length; k++) {
        salida[k] ^= u[k];
      }
    }
    return base64Encode(salida);
  }
}
