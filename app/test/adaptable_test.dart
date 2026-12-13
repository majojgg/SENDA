// GPE S6: cada pantalla en claro/oscuro, vertical, horizontal, tableta y letra al 200 %.
// Si algo se desborda (texto cortado, RenderFlex overflow), Flutter lanza un error y la prueba falla.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/core/idioma.dart';
import 'package:senda/screens/aurora/mini_retos_screen.dart';
import 'package:senda/screens/aurora/sesion_tutor_screen.dart';
import 'package:senda/screens/inicio_demo_screen.dart';
import 'package:senda/screens/integrantes.dart';
import 'package:senda/screens/maria/ficha_carrera_screen.dart';
import 'package:senda/screens/maria/mis_carreras_screen.dart';
import 'package:senda/screens/muestra_tipografica_screen.dart';
import 'package:senda/screens/steven/detalle_oferta_screen.dart';
import 'package:senda/screens/steven/donde_estudiar_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';
import 'package:senda/tema/tema_app.dart';

class _Disco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));
  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

Future<void> _fuentes() async {
  for (final familia in ['Fredoka', 'NunitoSans']) {
    // Un archivo estático por peso (assets/fonts/Familia-Peso.ttf), como en pubspec.yaml.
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

void main() {
  setUpAll(_fuentes);

  final pantallas = <String, Widget Function(ApiSimulada)>{
    'Inicio': (_) => const InicioDemoScreen(),
    'Mis carreras': (a) => MisCarrerasScreen(api: a, servicio: PerfilService(ClienteApi(cliente: a.cliente))),
    'Ficha de carrera': (a) => FichaCarreraScreen(api: a, servicio: FichaService(ClienteApi(cliente: a.cliente))),
    'Sesión con el tutor': (a) => SesionTutorScreen(api: a, servicio: ChatService(ClienteApi(cliente: a.cliente))),
    'Mini retos': (a) => MiniRetosScreen(api: a, servicio: RetosService(ClienteApi(cliente: a.cliente))),
    '¿Dónde estudiar?': (a) => DondeEstudiarScreen(api: a, servicio: OfertasService(ClienteApi(cliente: a.cliente))),
    'Detalle de institución': (a) =>
        DetalleOfertaScreen(oferta: ofertaEjemplo, api: a, servicio: OfertasService(ClienteApi(cliente: a.cliente))),
    'Muestra tipográfica': (_) => const MuestraTipograficaScreen(),
  };
  const tamanos = {'vertical': Size(411, 914), 'horizontal': Size(914, 411), 'tableta': Size(1280, 800)};

  for (final MapEntry(key: nombre, value: crear) in pantallas.entries) {
    for (final MapEntry(key: orientacion, value: tamano) in tamanos.entries) {
      for (final oscuro in [false, true]) {
        for (final escala in [1.0, 2.0]) {
          for (final idioma in const [Locale('es'), Locale('en')]) {
          testWidgets('$nombre · $orientacion · ${oscuro ? 'oscuro' : 'claro'} · letra ${escala * 100} % · ${idioma.languageCode}', (tester) async {
            tester.view.physicalSize = tamano;
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = escala;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
            final api = ApiSimulada(retardo: Duration.zero, retardoLento: Duration.zero, bundle: _Disco());
            await tester.pumpWidget(MaterialApp(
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
              home: crear(api),
            ));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          });
          }
        }
      }
    }
  }
}
