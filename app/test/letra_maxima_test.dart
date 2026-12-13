// Auditoría S6: pantallas corregidas con la letra máxima de iOS (3.12x).
// Si algo se desborda, Flutter lanza un error y la prueba falla.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/screens/inicio_demo_screen.dart';
import 'package:senda/screens/aurora/sesion_tutor_screen.dart';
import 'package:senda/screens/maria/mis_carreras_screen.dart';
import 'package:senda/services/api_simulada.dart';
import 'package:senda/services/servicios.dart';
import 'package:senda/tema/tema_app.dart';

class _Disco extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));
  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

ApiSimulada _api() => ApiSimulada(retardo: Duration.zero, retardoLento: Duration.zero, bundle: _Disco());

Future<void> _probar(WidgetTester tester, Widget pantalla, Size tamano) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 3.12;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(MaterialApp(theme: temaClaro, home: pantalla));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    for (final (f, r) in [('Fredoka', 'assets/fonts/Fredoka.ttf'), ('NunitoSans', 'assets/fonts/NunitoSans.ttf')]) {
      await (FontLoader(f)..addFont(Future.value(ByteData.sublistView(File(r).readAsBytesSync())))).load();
    }
  });

  testWidgets('Inicio en horizontal', (t) => _probar(t, const InicioDemoScreen(), const Size(874, 402)));

  testWidgets('Sesión con el tutor en vertical', (t) {
    final api = _api();
    final pantalla = SesionTutorScreen(api: api, servicio: ChatService(ClienteApi(cliente: api.cliente)));
    return _probar(t, pantalla, const Size(402, 874));
  });

  for (final tamano in const [Size(874, 402), Size(360, 640)]) {
    testWidgets('Mis carreras en $tamano', (t) {
      final api = _api();
      final pantalla = MisCarrerasScreen(api: api, servicio: PerfilService(ClienteApi(cliente: api.cliente)));
      return _probar(t, pantalla, tamano);
    });
  }
}
