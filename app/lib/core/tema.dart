import 'package:flutter/material.dart';

/// Paleta de Senda (prototipo de diseño del equipo).
class SendaColores {
  SendaColores._();

  static const crema = Color(0xFFFBF8EF);
  static const menta = Color(0xFFEEF5E4);
  static const tinta = Color(0xFF1F4A33);
  static const hoja = Color(0xFF3F7A24);
  static const durazno = Color(0xFFF8D3C8);
  static const coral = Color(0xFFB24A40);
  static const bosque = Color(0xFF2F5D43);
  static const verdeClaro = Color(0xFFA9CF86);
  static const borde = Color(0xFFDCE7CF);
  static const textoSuave = Color(0xFF5E7A68);

  static const celeste = Color(0xFFCFE5F5);
  static const celesteOscuro = Color(0xFF1F6A99);
  static const lila = Color(0xFFE3DBF4);
  static const lilaOscuro = Color(0xFF5A3FA0);
  static const amarillo = Color(0xFFFBEFC0);
  static const amarilloOscuro = Color(0xFF7A5A00);
  static const rosa = Color(0xFFF9D0D6);
  static const rosaOscuro = Color(0xFFA8324E);
  static const duraznoOscuro = Color(0xFFA0482A);
  static const verdeSuave = Color(0xFFD5EBC2);
}

/// Estilos de texto: Fredoka para títulos y Nunito Sans para el resto.
/// Las dos fuentes están en assets/fonts (licencia OFL de Google Fonts).
class SendaTexto {
  SendaTexto._();

  static TextStyle titulo({double size = 22, Color? color}) => TextStyle(
        fontFamily: 'Fredoka',
        fontSize: size,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
        color: color ?? SendaColores.tinta,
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
        color: color ?? SendaColores.tinta,
        height: altura ?? 1.3,
      );
}

ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: SendaColores.hoja,
    primary: SendaColores.hoja,
    onPrimary: Colors.white,
    secondary: SendaColores.verdeClaro,
    surface: SendaColores.crema,
    onSurface: SendaColores.tinta,
    error: SendaColores.coral,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: SendaColores.crema,
    fontFamily: 'NunitoSans',
    textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'NunitoSans',
          bodyColor: SendaColores.tinta,
          displayColor: SendaColores.tinta,
        ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: SendaColores.hoja,
      linearTrackColor: SendaColores.menta,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SendaColores.hoja,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: SendaTexto.titulo(size: 16, color: Colors.white),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: SendaColores.hoja,
      inactiveTrackColor: SendaColores.borde,
      thumbColor: SendaColores.hoja,
    ),
  );
}
