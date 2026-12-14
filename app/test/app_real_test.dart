// La app real: motor RIASEC, cuenta en el teléfono, recorrido completo y diseño adaptable.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/app/app_real.dart';
import 'package:senda/app/datos/almacen.dart';
import 'package:senda/app/datos/catalogo.dart';
import 'package:senda/app/datos/motor.dart';
import 'package:senda/app/estado.dart';
import 'package:senda/app/pantallas/acceso.dart';
import 'package:senda/app/pantallas/bienvenida.dart';
import 'package:senda/app/pantallas/carreras.dart';
import 'package:senda/app/pantallas/cuenta.dart';
import 'package:senda/app/pantallas/principal.dart';
import 'package:senda/app/pantallas/sesion.dart';
import 'package:senda/core/idioma.dart';
import 'package:senda/tema/tema_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Disco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));
  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

Future<void> _fuentes() async {
  for (final familia in ['Fredoka', 'NunitoSans']) {
    final cargador = FontLoader(familia);
    for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
      if (f.uri.pathSegments.last.startsWith('$familia-') && f.path.endsWith('.ttf')) {
        cargador.addFont(Future.value(ByteData.sublistView(Uint8List.fromList(f.readAsBytesSync()))));
      }
    }
    await cargador.load();
  }
}

Future<EstadoSenda> _estado({bool conCuenta = false}) async {
  SharedPreferences.setMockInitialValues({});
  final datos = await Almacen.abrir();
  if (conCuenta) {
    await datos.crearCuenta(
      nombre: 'Daniela',
      correo: 'daniela@ejemplo.com',
      contrasena: 'clave-de-prueba',
      mayorDeEdad: false,
      autorizaRepresentante: true,
    );
  }
  return EstadoSenda(catalogo: await Catalogo.cargar(_Disco()), datos: datos, bundle: _Disco());
}

/// Responde una sesión eligiendo siempre la opción con más peso en [letra].
void _responder(EstadoSenda e, int sesion, String letra) {
  for (final p in e.catalogo.sesiones[sesion - 1].preguntas) {
    final opciones = [...p.opciones]..sort((a, b) => (b.pesos[letra] ?? 0).compareTo(a.pesos[letra] ?? 0));
    e.datos.respuestas[p.id] = opciones.first.id;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fuentes);
  setUp(() => idiomaElegido.value = const Locale('es'));

  group('Motor', () {
    test('sin respuestas no inventa puntajes ni carreras', () async {
      final e = await _estado(conCuenta: true);
      expect(e.motor.puntajes, isNull);
      expect(e.motor.top3, isEmpty);
      expect(e.motor.sesionActual, 1);
    });

    test('los puntajes salen de las respuestas y cambian el top 3', () async {
      final e = await _estado(conCuenta: true);
      for (var s = 1; s <= 4; s++) {
        _responder(e, s, 'S');
      }
      expect(e.motor.ordenados.first, 'S');
      expect(e.motor.puntajes!['S'], 100);
      final sociales = e.motor.top3.map((r) => r.carrera.id).toList();
      expect(sociales.first, anyOf('educacion', 'psicologia', 'promocion'));

      for (var s = 1; s <= 4; s++) {
        _responder(e, s, 'R');
      }
      expect(e.motor.ordenados.first, 'R');
      expect(e.motor.top3.first.carrera.codigo, startsWith('R'));
    });

    test('la explicación no atribuye un lado que el estudiante no mostró', () async {
      final e = await _estado(conCuenta: true);
      _responder(e, 1, 'S');
      for (final r in e.motor.top3) {
        for (final l in e.motor.coincidencias(r.carrera)) {
          expect(e.motor.puntajes![l], greaterThan(0));
        }
      }
    });

    test('con «solo pública» el top 3 queda al alcance', () async {
      final e = await _estado(conCuenta: true);
      _responder(e, 1, 'E');
      e.datos.respuestas['s5p1'] = 'a';
      expect(e.motor.presupuesto, 0);
      expect(e.motor.top3, hasLength(3));
      expect(e.motor.top3.every((r) => r.alAlcance), isTrue);
      expect(e.motor.top3.map((r) => r.carrera.id), isNot(contains('marketing')));
    });

    test('todas las carreras tienen oferta en D4', () async {
      final e = await _estado();
      for (final c in e.catalogo.carreras) {
        expect(e.catalogo.ofertasDe(c), isNotEmpty, reason: c.id);
        expect(e.catalogo.ofertasDe(c, 'en'), hasLength(e.catalogo.ofertasDe(c).length));
      }
    });

    test('frases de riesgo sin importar tildes ni mayúsculas', () async {
      final e = await _estado();
      expect(e.motor.esRiesgo('A veces QUIERO MORIR'), isTrue);
      expect(e.motor.esRiesgo('tengo depresión'), isTrue);
      expect(e.motor.esRiesgo('I want to die'), isTrue);
      expect(e.motor.esRiesgo('me gusta dibujar casas'), isFalse);
    });

    test('afinidad entre 0 y 100', () {
      expect(Motor.afinidad(Motor.vector('SIA'), 'SIA'), 100);
      expect(Motor.afinidad({for (final l in letrasRiasec) l: 40}, 'SIA'), 50);
    });
  });

  group('Cuenta', () {
    test('se guarda, pide la contraseña correcta y se puede borrar', () async {
      final e = await _estado(conCuenta: true);
      e.datos.respuestas['s1p1'] = 'a';
      await e.datos.guardar();
      await e.datos.salir();

      final otra = await Almacen.abrir();
      expect(otra.dentro, isFalse);
      expect(otra.respuestas['s1p1'], 'a');
      expect(await otra.entrar('daniela@ejemplo.com', 'mala'), isFalse);
      expect(await otra.entrar(' Daniela@Ejemplo.com ', 'clave-de-prueba'), isTrue);

      final guardado = (await SharedPreferences.getInstance()).getString('senda_v1')!;
      expect(guardado, isNot(contains('clave-de-prueba')));

      await otra.borrarTodo();
      expect((await Almacen.abrir()).hayCuenta, isFalse);
    });

    test('racha de días seguidos', () async {
      final e = await _estado();
      final hoy = DateTime(2026, 12, 14);
      for (final d in [12, 13, 14]) {
        e.datos.marcarHoy(DateTime(2026, 12, d));
      }
      expect(e.datos.racha(hoy), 3);
      expect(e.datos.racha(DateTime(2026, 12, 15)), 3);
      expect(e.datos.racha(DateTime(2026, 12, 16)), 0);
    });
  });

  testWidgets('recorrido: registro, sesión, perfil, carreras y ficha', (tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final e = (await tester.runAsync(_estado))!;
    await tester.pumpWidget(AppReal(estado: e));
    await tester.pumpAndSettle();

    await tester.tap(find.text('¡Empezar mi senda!'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), 'Daniela');
    await tester.enterText(campos.at(1), 'daniela@ejemplo.com');
    await tester.enterText(campos.at(2), 'clave-de-prueba');
    await tester.pump();
    Future<void> marcar(String texto) async {
      await tester.scrollUntilVisible(find.text(texto), 150, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text(texto));
      await tester.pumpAndSettle();
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    await marcar('Mi representante autoriza');
    await marcar('Acepto el uso de mis datos');
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(e.datos.dentro, isTrue);
    expect(find.text('¡Hola, Daniela!'), findsOneWidget);

    // Sesión 1 desde la pestaña Brote, eligiendo siempre la primera opción.
    await tester.tap(find.text('Brote'));
    await tester.pumpAndSettle();
    expect(find.text('Modo guiado sin IA · elige una opción'), findsOneWidget);
    for (final p in e.catalogo.sesiones[0].preguntas) {
      final opcion = find.text(p.opciones.first.texto.es).last;
      await tester.ensureVisible(opcion);
      await tester.pumpAndSettle();
      await tester.tap(opcion);
      await tester.pumpAndSettle();
    }
    expect(e.motor.sesionesTerminadas, 1);

    await tester.tap(find.text('Ver mi perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Eres más'), findsOneWidget);

    await tester.tap(find.text('Carreras'));
    await tester.pumpAndSettle();
    expect(find.text('Carreras que van contigo'), findsOneWidget);
    final primera = e.motor.top3.first;
    await tester.tap(find.text(primera.carrera.nombre.es));
    await tester.pumpAndSettle();
    expect(find.text('FICHA DE CARRERA · #1'), findsOneWidget);
    expect(find.text('${primera.afinidad}%'), findsOneWidget);
  });

  testWidgets('un texto de riesgo deriva al DECE', (tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final e = (await tester.runAsync(() => _estado(conCuenta: true)))!;
    await tester.pumpWidget(AppReal(estado: e));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brote'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Quiero contarle algo a Brote'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quiero contarle algo a Brote'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ya no puedo más');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('¿Necesitas hablar con alguien?'), findsOneWidget);
    expect(e.datos.comentarios.single.apoyo, isTrue);
    expect(e.datos.respuestas, isEmpty);
  });

  group('Diseño adaptable de la app', () {
    final pantallas = <String, Widget Function(EstadoSenda)>{
      'bienvenida': (_) => const Bienvenida(),
      'registro': (_) => const Registro(),
      'entrar': (_) => const Entrar(),
      'senda': (_) => const Principal(),
      'perfil': (e) => const Principal(),
      'carreras': (e) => const Principal(),
      'sesión': (_) => const PantallaSesion(numero: 2),
      'ficha': (e) => Ficha(puesto: 1, recomendacion: e.motor.top3.first),
      'cuenta': (_) => const Cuenta(),
    };
    const tamanos = {'vertical': Size(360, 740), 'horizontal': Size(914, 411), 'tableta': Size(1280, 800)};

    for (final MapEntry(key: nombre, value: crear) in pantallas.entries) {
      for (final MapEntry(key: orientacion, value: tamano) in tamanos.entries) {
        for (final (oscuro, escala, idioma) in [(false, 1.0, 'es'), (true, 2.0, 'es'), (false, 2.0, 'en')]) {
          testWidgets('$nombre · $orientacion · ${oscuro ? 'oscuro' : 'claro'} · ${escala * 100} % · $idioma', (
            tester,
          ) async {
            tester.view.physicalSize = tamano;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = escala;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
            final e = (await tester.runAsync(() => _estado(conCuenta: true)))!;
            _responder(e, 1, 'I');
            e.pestana.value = switch (nombre) {
              'perfil' => 2,
              'carreras' => 3,
              _ => 0,
            };
            await tester.pumpWidget(
              MaterialApp(
                theme: temaClaro,
                darkTheme: temaOscuro,
                themeMode: oscuro ? ThemeMode.dark : ThemeMode.light,
                locale: Locale(idioma),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => Senda(estado: e, child: child!),
                home: crear(e),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            // Recorre la lista principal para construir también lo que queda abajo.
            final lista = find.byType(Scrollable);
            if (lista.evaluate().isNotEmpty) {
              for (var i = 0; i < 6; i++) {
                await tester.drag(lista.first, const Offset(0, -400), warnIfMissed: false);
                await tester.pumpAndSettle();
              }
            }
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
