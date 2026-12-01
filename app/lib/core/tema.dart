import 'package:flutter/material.dart';

/// Estilos de texto: Fredoka para títulos y Nunito Sans para el resto.
/// No fijan color: si no se pasa, el texto hereda onSurface del tema (claro u oscuro).
/// Las dos fuentes están en assets/fonts (licencia OFL de Google Fonts).
class SendaTexto {
  SendaTexto._();

  static TextStyle titulo({double size = 22, Color? color}) => TextStyle(
        fontFamily: 'Fredoka',
        fontSize: size,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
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
        fontFamily: 'NunitoSans',
        fontSize: size,
        fontWeight: FontWeight.values[(peso ~/ 100) - 1],
        fontVariations: [FontVariation('wght', peso.toDouble())],
        color: color,
        height: altura ?? 1.3,
      );
}
