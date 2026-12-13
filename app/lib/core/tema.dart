import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Estilos de texto: Fredoka para títulos y Nunito Sans para el resto.
/// No fijan color: si no se pasa, el texto hereda onSurface del tema (claro u oscuro).
/// Las familias salen de [Fuentes] (tema_app.dart) y los pesos, de los archivos
/// estáticos declarados con weight en pubspec.yaml (licencia OFL de Google Fonts).
class SendaTexto {
  SendaTexto._();

  static TextStyle titulo({double size = 22, Color? color}) => TextStyle(
        fontFamily: Fuentes.titulos,
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.15,
      );

  static TextStyle cuerpo({
    double size = 15,
    int peso = 500,
    Color? color,
    double? altura,
  }) =>
      TextStyle(
        fontFamily: Fuentes.cuerpo,
        fontSize: size,
        fontWeight: FontWeight.values[(peso ~/ 100) - 1],
        color: color,
        height: altura ?? 1.3,
      );
}
