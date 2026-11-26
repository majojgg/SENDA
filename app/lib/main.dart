import 'package:flutter/material.dart';

import 'core/tema.dart';
import 'screens/donde_estudiar_screen.dart';
import 'screens/inicio_demo_screen.dart';
import 'screens/mis_carreras_screen.dart';
import 'screens/sesion_tutor_screen.dart';

/// Para abrir una sola pantalla directamente:
///   flutter run --dart-define=PANTALLA=maria     (Mis carreras)
///   flutter run --dart-define=PANTALLA=aurora    (Sesión con el tutor)
///   flutter run --dart-define=PANTALLA=steven    (¿Dónde estudiar?)
/// Sin la variable se abre la portada con las tres.
const _pantalla = String.fromEnvironment('PANTALLA');

void main() => runApp(const SendaApp());

class SendaApp extends StatelessWidget {
  const SendaApp({super.key});

  Widget get _inicio => switch (_pantalla) {
        'maria' => const MisCarrerasScreen(),
        'aurora' => const SesionTutorScreen(),
        'steven' => const DondeEstudiarScreen(),
        _ => const InicioDemoScreen(),
      };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Senda',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: _inicio,
    );
  }
}
