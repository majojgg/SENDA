// Auditoría S6: pantallas corregidas con la letra máxima de iOS (3.12x).
// Si algo se desborda, Flutter lanza un error y la prueba falla.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senda/screens/inicio_demo_screen.dart';
import 'package:senda/tema/tema_app.dart';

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
}
