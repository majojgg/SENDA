// Genera imágenes de VISTA PREVIA de las 6 pantallas (4 estados cada una) en docs/vista_previa/.
// Son imágenes hechas en la computadora, NO las capturas del teléfono que pide el informe.
//
//   cd app
//   flutter test tool/vista_previa.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/core/idioma.dart';
import 'package:senda/core/recursos.dart';
import 'package:senda/tema/tema_app.dart';
import 'package:senda/screens/aurora/mini_retos_screen.dart';
import 'package:senda/screens/aurora/sesion_tutor_screen.dart';
import 'package:senda/screens/maria/ficha_carrera_screen.dart';
import 'package:senda/screens/maria/mis_carreras_screen.dart';
import 'package:senda/screens/integrantes.dart';
import 'package:senda/screens/steven/detalle_oferta_screen.dart';
import 'package:senda/screens/steven/donde_estudiar_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';

class _BundleDeDisco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));

  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

Future<void> _cargarFuentes() async {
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

  // Fuente de íconos de Material (viene con el SDK de Flutter); sin ella los íconos salen como cuadritos.
  final raiz = Platform.environment['FLUTTER_ROOT'];
  if (raiz != null) {
    for (final nombre in ['MaterialIcons-Regular.otf', 'materialicons-regular.otf']) {
      final archivo = File('$raiz/bin/cache/artifacts/material_fonts/$nombre');
      if (archivo.existsSync()) {
        final cargador = FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(archivo.readAsBytesSync()))));
        await cargador.load();
        break;
      }
    }
  }
}

final _pantallas = <String, Widget Function(ApiSimulada)>{
  'maria_1': (a) => MisCarrerasScreen(api: a, servicio: PerfilService(ClienteApi(cliente: a.cliente))),
  'maria_2': (a) => FichaCarreraScreen(api: a, servicio: FichaService(ClienteApi(cliente: a.cliente))),
  'aurora_1': (a) => SesionTutorScreen(api: a, servicio: ChatService(ClienteApi(cliente: a.cliente))),
  'aurora_2': (a) => MiniRetosScreen(api: a, servicio: RetosService(ClienteApi(cliente: a.cliente))),
  'steven_1': (a) => DondeEstudiarScreen(api: a, servicio: OfertasService(ClienteApi(cliente: a.cliente))),
  'steven_2': (a) => DetalleOfertaScreen(oferta: ofertaEjemplo, api: a, servicio: OfertasService(ClienteApi(cliente: a.cliente))),
};

const _estados = {
  'carga': ModoApi.normal,
  'error': ModoApi.error,
  'vacio': ModoApi.vacio,
  'datos': ModoApi.normal,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_cargarFuentes);

  for (final pantalla in _pantallas.entries) {
    for (final estado in _estados.entries) {
      testWidgets('${pantalla.key} ${estado.key}', (tester) async {
        tester.view.physicalSize = const Size(824, 1830);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.reset);

        final api = ApiSimulada(
          retardo: const Duration(milliseconds: 500),
          retardoLento: const Duration(milliseconds: 500),
          bundle: _BundleDeDisco(),
        )..modo.value = estado.value;

        await tester.pumpWidget(MaterialApp(
          theme: temaClaro,
          debugShowCheckedModeBanner: false,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: pantalla.value(api),
        ));
        await tester.runAsync(() => precacheImage(const AssetImage(Imagenes.brote), tester.element(find.byType(Scaffold))));

        if (estado.key == 'carga') {
          await tester.pump(const Duration(milliseconds: 150));
        } else {
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();
        }

        await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/vista_previa/${pantalla.key}_${estado.key}.png'));

        // Deja terminar la espera simulada para que no queden temporizadores pendientes.
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      });
    }
  }
}
