import 'package:flutter/material.dart';

import '../core/idioma.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../tema/tema_app.dart';

/// Etiqueta «Pública / Particular / Instituto» con su color. Antes estaba repetida
/// como getter `_tipo` en la tarjeta y en el detalle.
class EtiquetaTipoOferta extends StatelessWidget {
  const EtiquetaTipoOferta(this.tipo, {super.key});
  final String tipo;

  @override
  Widget build(BuildContext context) {
    final (texto, fondo, color) = switch (tipo) {
      'publica' => (context.t.tipoPublica, context.acentos.fondo(Acento.verde), context.acentos.texto(Acento.verde)),
      'particular' => (context.t.tipoParticular, context.acentos.fondo(Acento.lila), context.acentos.texto(Acento.lila)),
      _ => (context.t.tipoInstituto, context.acentos.fondo(Acento.celeste), context.acentos.texto(Acento.celeste)),
    };
    return Etiqueta(texto, fondo: fondo, color: color);
  }
}

/// Texto de la modalidad en el idioma activo. La API usa los valores «Presencial»,
/// «En línea» y «Presencial y en línea» como códigos (también en el filtro).
String textoModalidad(AppLocalizations t, String? valor) => switch (valor) {
      null => t.modalidadConsultar,
      'Presencial' => t.modalidadPresencial,
      'En línea' => t.modalidadEnLinea,
      'Presencial y en línea' => t.modalidadMixta,
      _ => valor,
    };

/// Cuadro con un costo (por semestre o carrera completa). Estaba duplicado en las dos pantallas.
class CifraCosto extends StatelessWidget {
  const CifraCosto({super.key, required this.titulo, required this.valor, this.destacado = false});
  final String titulo;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: destacado ? context.colores.primaryContainer : context.colores.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: SendaTexto.cuerpo(size: 11, peso: 800, color: context.colores.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(valor, style: SendaTexto.titulo(context, size: 17, color: destacado ? context.colores.primary : context.colores.onSurface)),
        ],
      ),
    );
  }
}
