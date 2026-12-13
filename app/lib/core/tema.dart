import 'package:flutter/material.dart';

/// Estilos de texto: Fredoka para títulos y Nunito Sans para el resto.
/// Ninguno escribe el nombre de una familia: las dos salen del ThemeData de tema_app.dart
/// (fontFamily del tema para el cuerpo y textTheme.titleLarge para los títulos), y los
/// pesos, de los archivos estáticos declarados con weight en pubspec.yaml.
/// No fijan color: si no se pasa, el texto hereda onSurface del tema (claro u oscuro).
class SendaTexto {
  SendaTexto._();

  /// Títulos: familia y peso del textTheme del tema (titleLarge = Fredoka 600).
  /// Solo se elige el tamaño y, si hace falta, el color.
  static TextStyle titulo(BuildContext context, {double size = 22, Color? color}) {
    final delTema = Theme.of(context).textTheme.titleLarge!;
    return TextStyle(
      fontFamily: delTema.fontFamily,
      fontWeight: delTema.fontWeight,
      fontSize: size,
      color: color,
      height: 1.15,
    );
  }

  static TextStyle cuerpo({
    double size = 15,
    int peso = 500,
    Color? color,
    double? altura,
  }) =>
      TextStyle(
        // Sin fontFamily: el texto hereda Nunito Sans del ThemeData (fontFamily del tema),
        // a través del DefaultTextStyle. Aquí solo se elige tamaño, peso y color.
        fontSize: size,
        fontWeight: FontWeight.values[(peso ~/ 100) - 1],
        color: color,
        height: altura ?? 1.3,
      );
}
