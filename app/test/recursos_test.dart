// GPE S7: imágenes por densidad y por modo, fuente del cliente con sus pesos y
// textos en dos idiomas (plural, descripciones del ARB y menú de idioma).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/core/idioma.dart';
import 'package:senda/core/recursos.dart';
import 'package:senda/core/widgets.dart';
import 'package:senda/main.dart';
import 'package:senda/screens/aurora/sesion_tutor_screen.dart';
import 'package:senda/screens/maria/mis_carreras_screen.dart';
import 'package:senda/screens/muestra_tipografica_screen.dart';
import 'package:senda/screens/steven/donde_estudiar_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';
import 'package:senda/tema/tema_app.dart';

class _BundleDeDisco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));

  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

Future<void> _cargarFuentes() async {
  for (final familia in [Fuentes.titulos, Fuentes.cuerpo]) {
    final cargador = FontLoader(familia);
    final archivos = Directory('assets/fonts').listSync().whereType<File>().where(
          (f) => f.uri.pathSegments.last.startsWith('$familia-') && f.path.endsWith('.ttf'),
        );
    for (final archivo in archivos) {
      cargador.addFont(Future.value(ByteData.sublistView(Uint8List.fromList(archivo.readAsBytesSync()))));
    }
    await cargador.load();
  }
}

Widget _app(Widget pantalla, {Locale idioma = const Locale('es'), bool oscuro = false}) => MaterialApp(
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: oscuro ? ThemeMode.dark : ThemeMode.light,
      locale: idioma,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        ClienteApi.idioma = context.idioma;
        return child!;
      },
      home: pantalla,
    );

/// Archivos .dart de lib/ escritos por el grupo (sin los generados de l10n).
Iterable<File> _codigo() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !f.path.contains('${Platform.pathSeparator}l10n${Platform.pathSeparator}'));

/// Opción del menú de idioma (se toca el ítem completo, no solo su texto).
Finder _opcion(String texto) =>
    find.ancestor(of: find.text(texto), matching: find.byType(CheckedPopupMenuItem<int>));

void main() {
  setUpAll(_cargarFuentes);

  group('Imágenes', () {
    test('cada imagen de Imagenes tiene su base y sus variantes 2.0x y 3.0x', () async {
      for (final ruta in [Imagenes.brote, Imagenes.broteOscuro]) {
        final nombre = ruta.split('/').last;
        final anchos = <int>[];
        for (final carpeta in ['assets/images', 'assets/images/2.0x', 'assets/images/3.0x']) {
          final archivo = File('$carpeta/$nombre');
          expect(archivo.existsSync(), isTrue, reason: archivo.path);
          final codec = await ui.instantiateImageCodec(archivo.readAsBytesSync());
          anchos.add((await codec.getNextFrame()).image.width);
        }
        expect(anchos, [160, 320, 480], reason: nombre);
      }
    });

    test('ninguna pantalla escribe una ruta de assets: todas están en recursos.dart', () {
      final sueltas = [
        for (final f in _codigo())
          if (!f.path.endsWith('recursos.dart') && RegExp(r"""['"]assets/""").hasMatch(f.readAsStringSync())) f.path,
      ];
      expect(sueltas, isEmpty);
    });

    for (final oscuro in [false, true]) {
      testWidgets('Brote usa su versión ${oscuro ? 'oscura' : 'clara'} según Theme.brightness', (tester) async {
        await tester.pumpWidget(_app(const Scaffold(body: Center(child: BroteAvatar(tamano: 96))), oscuro: oscuro));
        final imagen = tester.widget<Image>(find.byType(Image)).image as AssetImage;
        expect(imagen.assetName, oscuro ? Imagenes.broteOscuro : Imagenes.brote);
      });
    }
  });

  group('Fuente', () {
    test('pubspec.yaml declara un archivo con weight por cada peso, y los archivos existen', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final pares = RegExp(r'- asset: (assets/fonts/(\w+)-\w+\.ttf)\s+weight: (\d+)').allMatches(pubspec);
      final pesos = <String, Set<int>>{};
      for (final m in pares) {
        expect(File(m.group(1)!).existsSync(), isTrue, reason: m.group(1));
        pesos.putIfAbsent(m.group(2)!, () => {}).add(int.parse(m.group(3)!));
      }
      expect(pesos[Fuentes.titulos], {600});
      expect(pesos[Fuentes.cuerpo], {400, 500, 600, 700, 800, 900});
    });

    test('el tema aplica la fuente y nadie usa fontVariations', () {
      expect(temaClaro.textTheme.bodyMedium!.fontFamily, Fuentes.cuerpo);
      expect(temaOscuro.textTheme.bodyMedium!.fontFamily, Fuentes.cuerpo);
      expect(temaClaro.textTheme.titleLarge!.fontFamily, Fuentes.titulos);
      expect([for (final f in _codigo()) if (f.readAsStringSync().contains('FontVariation(')) f.path], isEmpty);
    });

    testWidgets('muestra tipográfica: la frase sale en cada peso con la familia del tema', (tester) async {
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(const MuestraTipograficaScreen()));
      final frase = lookupAppLocalizations(const Locale('es')).muestraFrase;
      final estilos = [
        for (final r in tester.widgetList<RichText>(find.byType(RichText)))
          if (r.text.toPlainText() == frase) r.text.style!,
      ];
      expect([for (final e in estilos) e.fontFamily], [Fuentes.titulos, for (var i = 0; i < 6; i++) Fuentes.cuerpo]);
      expect([for (final e in estilos.skip(1)) e.fontWeight!.value], [400, 500, 600, 700, 800, 900]);
    });
  });

  group('Textos', () {
    test('plural de opciones con 0, 1 y varias, en español y en inglés', () {
      final es = lookupAppLocalizations(const Locale('es'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect([es.nOpciones(0), es.nOpciones(1), es.nOpciones(15)], ['Ninguna opción', '1 opción', '15 opciones']);
      expect([en.nOpciones(0), en.nOpciones(1), en.nOpciones(15)], ['No options', '1 option', '15 options']);
    });

    test('Sesión con el tutor: plural de respuestas con 0, 1 y varias, en español y en inglés', () {
      final es = lookupAppLocalizations(const Locale('es'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect([es.respuestasSesion(0), es.respuestasSesion(1), es.respuestasSesion(3)], [
        'Todavía no has respondido en esta sesión',
        'Llevas 1 respuesta en esta sesión',
        'Llevas 3 respuestas en esta sesión',
      ]);
      expect([en.respuestasSesion(0), en.respuestasSesion(1), en.respuestasSesion(3)], [
        "You haven't answered yet in this session",
        'You have given 1 answer in this session',
        'You have given 3 answers in this session',
      ]);
    });

    testWidgets('Sesión con el tutor: el contador cambia en vivo: 1, luego 0 (sin datos) y 1 al responder', (tester) async {
      tester.view.physicalSize = const Size(412, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = ApiSimulada(retardo: Duration.zero, retardoLento: Duration.zero, bundle: _BundleDeDisco());
      await tester.pumpWidget(_app(SesionTutorScreen(api: api, servicio: ChatService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('Llevas 1 respuesta en esta sesión'), findsOneWidget);

      await tester.tap(find.byTooltip('Modo de demostración'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sin datos (vacío)'));
      await tester.pumpAndSettle();
      expect(find.text('Todavía no has respondido en esta sesión'), findsOneWidget);

      await tester.tap(find.text('¡Estoy listo!'));
      await tester.pumpAndSettle();
      expect(find.text('Llevas 1 respuesta en esta sesión'), findsOneWidget);
    });

    test('cada clave del ARB español tiene descripción y está traducida al inglés', () {
      Map<String, dynamic> leer(String idioma) =>
          jsonDecode(File('lib/l10n/app_$idioma.arb').readAsStringSync()) as Map<String, dynamic>;
      final es = leer('es');
      final en = leer('en');
      final claves = es.keys.where((k) => !k.startsWith('@')).toList();
      expect(claves.length, greaterThanOrEqualTo(160));
      for (final k in claves) {
        expect((es['@$k'] as Map?)?['description'], isA<String>(), reason: k);
        expect(en[k], isA<String>(), reason: k);
      }
    });

    testWidgets('¿Dónde estudiar?: el contador usa el plural con 0, 1 y varias', (tester) async {
      tester.view.physicalSize = const Size(412, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = ApiSimulada(retardo: Duration.zero, retardoLento: Duration.zero, bundle: _BundleDeDisco());
      await tester.pumpWidget(_app(DondeEstudiarScreen(api: api, servicio: OfertasService(ClienteApi(cliente: api.cliente)))));
      await tester.pumpAndSettle();
      expect(find.text('15 opciones'), findsOneWidget);

      await tester.tap(find.byTooltip('Modo de demostración'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sin datos (vacío)'));
      await tester.pumpAndSettle();
      expect(find.text('Ninguna opción'), findsOneWidget);
    });

    testWidgets('menú de idioma: cambia en vivo y vuelve al idioma del teléfono', (tester) async {
      addTearDown(() => idiomaElegido.value = null);
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(const SendaApp());
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget); // teléfono en inglés

      await tester.tap(find.byTooltip('Change language'));
      await tester.pumpAndSettle();
      await tester.tap(_opcion('Español'));
      await tester.pumpAndSettle();
      expect(find.text('Inicio'), findsOneWidget);

      await tester.tap(find.byTooltip('Cambiar idioma'));
      await tester.pumpAndSettle();
      await tester.tap(_opcion('Idioma del teléfono'));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('si el idioma cambia con la pantalla abierta, la API se vuelve a pedir en el idioma nuevo',
        (tester) async {
      addTearDown(() => ClienteApi.idioma = 'es');
      tester.view.physicalSize = const Size(412, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = ApiSimulada(retardo: Duration.zero, retardoLento: Duration.zero, bundle: _BundleDeDisco());
      final pantalla = MisCarrerasScreen(api: api, servicio: PerfilService(ClienteApi(cliente: api.cliente)));
      await tester.pumpWidget(_app(pantalla));
      await tester.pumpAndSettle();
      expect(find.text('Arquitectura'), findsOneWidget);

      await tester.pumpWidget(_app(pantalla, idioma: const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('Architecture'), findsOneWidget);
      expect(find.text('Arquitectura'), findsNothing);
    });
  });
}
