import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets.dart';
import 'integrantes.dart';
import 'menu_integrante_screen.dart';

/// Portada de la Fase I: un acceso por integrante, y cada uno abre sus 2 pantallas.
/// Las pantallas todavía no están conectadas entre sí (eso es de la Fase II).
class InicioDemoScreen extends StatelessWidget {
  const InicioDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            const Center(child: BroteAvatar(tamano: 150)),
            const SizedBox(height: 16),
            Text(
              'SENDA',
              textAlign: TextAlign.center,
              style: SendaTexto.titulo(size: 44, color: SendaColores.hoja),
            ),
            const SizedBox(height: 6),
            Text(
              'Encuentra tu camino. Brote te acompaña en cada paso.',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 16, peso: 700),
            ),
            const SizedBox(height: 4),
            Text(
              'Proyecto integrador · Fase I · dos pantallas por integrante',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 13, color: SendaColores.textoSuave),
            ),
            const SizedBox(height: 24),
            for (final integrante in integrantes) ...[
              _Entrada(integrante: integrante),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 6),
            Text(
              'Datos de ejemplo servidos por una API simulada. '
              'Usa el ícono del frasco en cada pantalla para ver los estados de carga, error y vacío.',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entrada extends StatelessWidget {
  const _Entrada({required this.integrante});
  final Integrante integrante;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => MenuIntegranteScreen(integrante: integrante)),
      ),
      child: TarjetaSenda(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: integrante.fondo, borderRadius: BorderRadius.circular(16)),
              child: Icon(Icons.person_outline_rounded, color: integrante.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(integrante.nombre, style: SendaTexto.cuerpo(size: 12, peso: 900, color: integrante.color)),
                  Text('${integrante.nombre.split(' ').first}: mis 2 pantallas', style: SendaTexto.titulo(size: 18)),
                  Text(
                    integrante.pantallas.map((p) => p.titulo).join(' · '),
                    style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: SendaColores.textoSuave),
          ],
        ),
      ),
    );
  }
}
