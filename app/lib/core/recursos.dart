import 'package:flutter/material.dart';

/// Rutas de las imágenes de Senda, en un solo lugar.
///
/// Las pantallas piden cada imagen por su nombre lógico (`Imagenes.brote`), nunca
/// con la ruta escrita. Si mañana cambia el logotipo, se cambia aquí.
///
/// Cada imagen tiene su versión base (1x, 160 px) en assets/images/ y sus variantes
/// en assets/images/2.0x/ (320 px) y assets/images/3.0x/ (480 px). Aquí siempre va
/// la ruta de la base: Flutter elige sola la variante según la densidad del teléfono.
class Imagenes {
  Imagenes._();

  /// Brote, la mascota y logotipo de Senda, sobre su fondo verde claro.
  static const brote = 'assets/images/brote.webp';

  /// Brote sobre fondo verde bosque, para el modo oscuro.
  static const broteOscuro = 'assets/images/brote_oscuro.webp';

  /// La versión de Brote que corresponde al modo activo (claro u oscuro).
  static String broteSegun(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? broteOscuro : brote;
}

/// Carpetas de los JSON que sirve la API simulada (Fase I).
class DatosApi {
  DatosApi._();

  static const carpeta = 'assets/api/';
  static const carpetaIngles = 'assets/api/en/';

  /// Ruta del archivo según el idioma: los datos en inglés viven en su propia carpeta.
  static String ruta(String archivo, String idioma) =>
      idioma == 'en' ? '$carpetaIngles$archivo' : '$carpeta$archivo';
}

/// Contenido fijo de la app: cuestionario, catálogo de carreras y frases de riesgo.
class DatosSenda {
  DatosSenda._();

  static const sesiones = 'assets/datos/sesiones.json';
  static const carreras = 'assets/datos/carreras.json';
  static const riesgo = 'assets/datos/riesgo.json';
}
