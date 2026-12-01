import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets.dart';

/// Etiqueta «Pública / Particular / Instituto» con su color. Antes estaba repetida
/// como getter `_tipo` en la tarjeta y en el detalle.
class EtiquetaTipoOferta extends StatelessWidget {
  const EtiquetaTipoOferta(this.tipo, {super.key});
  final String tipo;

  @override
  Widget build(BuildContext context) {
    final (texto, fondo, color) = switch (tipo) {
      'publica' => ('Pública', SendaColores.verdeSuave, const Color(0xFF2F7A3A)),
      'particular' => ('Particular', SendaColores.lila, SendaColores.lilaOscuro),
      _ => ('Instituto', SendaColores.celeste, SendaColores.celesteOscuro),
    };
    return Etiqueta(texto, fondo: fondo, color: color);
  }
}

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
        color: destacado ? SendaColores.verdeSuave : SendaColores.menta,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: SendaTexto.cuerpo(size: 11, peso: 800, color: SendaColores.textoSuave)),
          const SizedBox(height: 2),
          Text(valor, style: SendaTexto.titulo(size: 17, color: destacado ? SendaColores.hoja : SendaColores.tinta)),
        ],
      ),
    );
  }
}
