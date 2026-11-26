import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets.dart';
import 'donde_estudiar_screen.dart';
import 'mis_carreras_screen.dart';
import 'sesion_tutor_screen.dart';

/// Portada de la Fase I: lista las tres pantallas, una por integrante.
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
              'Proyecto integrador · Fase I · una pantalla por integrante',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 13, color: SendaColores.textoSuave),
            ),
            const SizedBox(height: 24),
            _Entrada(
              integrante: 'María Guanca',
              pantalla: 'Mis carreras (top 3 y radar)',
              icono: Icons.school_outlined,
              fondo: SendaColores.celeste,
              color: SendaColores.celesteOscuro,
              destino: (_) => const MisCarrerasScreen(),
            ),
            const SizedBox(height: 14),
            _Entrada(
              integrante: 'Aurora Zhuma',
              pantalla: 'Sesión con el tutor (chat)',
              icono: Icons.chat_bubble_outline_rounded,
              fondo: SendaColores.lila,
              color: SendaColores.lilaOscuro,
              destino: (_) => const SesionTutorScreen(),
            ),
            const SizedBox(height: 14),
            _Entrada(
              integrante: 'Steven Chininin',
              pantalla: '¿Dónde estudiar?',
              icono: Icons.place_outlined,
              fondo: SendaColores.durazno,
              color: SendaColores.duraznoOscuro,
              destino: (_) => const DondeEstudiarScreen(),
            ),
            const SizedBox(height: 20),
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
  const _Entrada({
    required this.integrante,
    required this.pantalla,
    required this.icono,
    required this.fondo,
    required this.color,
    required this.destino,
  });

  final String integrante;
  final String pantalla;
  final IconData icono;
  final Color fondo;
  final Color color;
  final WidgetBuilder destino;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: destino)),
      child: TarjetaSenda(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(16)),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(integrante, style: SendaTexto.cuerpo(size: 12, peso: 900, color: color)),
                  Text(pantalla, style: SendaTexto.titulo(size: 18)),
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
