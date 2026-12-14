import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../estado.dart';
import 'cuenta.dart';
import 'sesion.dart';

/// Pantalla 5 del prototipo: el perfil RIASEC calculado con las respuestas.
class Perfil extends StatelessWidget {
  const Perfil({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final puntajes = estado.motor.puntajes;
    final orden = estado.motor.ordenados;
    final cuenta = Padding(
      padding: const EdgeInsets.only(top: 16),
      child: BotonSenda(
        context.t.appMiCuenta,
        secundario: true,
        alTocar: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Cuenta())),
      ),
    );

    final List<Widget> hijos;
    if (puntajes == null) {
      hijos = [
        EstadoMensaje(
          mostrarBrote: true,
          titulo: context.t.appPerfilVacioTitulo,
          detalle: context.t.appPerfilVacioDetalle,
        ),
        BotonSenda(context.t.appEmpezarSesion, alTocar: () => abrirSesion(context, estado.motor.sesionActual ?? 5)),
        cuenta,
      ];
    } else {
      final principal = tipoPorLetra(orden.first);
      hijos = [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Etiqueta(
                    context.t.sesionesDeTotal(estado.motor.sesionesTerminadas, 5),
                    fondo: context.acentos.fondo(Acento.amarillo),
                    color: context.acentos.texto(Acento.amarillo),
                  ),
                  const SizedBox(height: 8),
                  Text(context.t.eresMas.trim(), style: SendaTexto.titulo(context, size: 32)),
                  Text(
                    principal.adjetivo(context.t),
                    style: SendaTexto.titulo(context, size: 32, color: context.acentos.texto(principal.acento)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    // Solo se nombran si de verdad puntuaron.
                    puntajes[orden[2]]! > 0
                        ? context.t.appTambienTienes(
                            tipoPorLetra(orden[1]).adjetivo(context.t),
                            tipoPorLetra(orden[2]).adjetivo(context.t),
                          )
                        : context.t.perfilSeCompleta,
                    style: SendaTexto.cuerpo(size: 14, peso: 700, color: context.colores.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const BroteAvatar(tamano: 88),
          ],
        ),
        const SizedBox(height: 14),
        TarjetaSenda(
          child: SizedBox(height: 300, child: _Radar(puntajes: puntajes)),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, medidas) {
            final dos = medidas.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 320;
            final ancho = dos ? (medidas.maxWidth - 14) / 2 : medidas.maxWidth;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final tipo in tiposRiasec)
                  SizedBox(
                    width: ancho,
                    child: _TarjetaTipo(
                      tipo: tipo,
                      puntaje: puntajes[tipo.letra]!,
                      top: orden.take(3).contains(tipo.letra),
                    ),
                  ),
              ],
            );
          },
        ),
        cuenta,
      ];
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        for (final hijo in hijos)
          Center(
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: hijo),
          ),
      ],
    );
  }
}

class _TarjetaTipo extends StatelessWidget {
  const _TarjetaTipo({required this.tipo, required this.puntaje, required this.top});
  final TipoRiasec tipo;
  final double puntaje;
  final bool top;

  @override
  Widget build(BuildContext context) {
    final fondo = context.acentos.fondo(tipo.acento);
    final tinta = context.acentos.texto(tipo.acento);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: sombraDe(context, fondo), offset: const Offset(0, 4))],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colores.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(tipo.letra, style: SendaTexto.titulo(context, size: 16, color: tinta)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(tipo.nombre(context.t), style: SendaTexto.titulo(context, size: 14, color: tinta)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: puntaje / 100,
                        minHeight: 11,
                        color: tinta,
                        backgroundColor: context.colores.surfaceContainerLow,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${puntaje.round()}', style: SendaTexto.cuerpo(size: 14, peso: 900, color: tinta)),
                ],
              ),
            ],
          ),
        ),
        if (top)
          Positioned(
            top: -9,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
              decoration: BoxDecoration(
                color: context.colores.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tinta.withValues(alpha: 0.4), width: 2),
              ),
              child: Text(context.t.appTop, style: SendaTexto.cuerpo(size: 11, peso: 900, color: tinta)),
            ),
          ),
      ],
    );
  }
}

class _Radar extends StatelessWidget {
  const _Radar({required this.puntajes});
  final Map<String, double> puntajes;

  @override
  Widget build(BuildContext context) {
    final rejilla = BorderSide(color: context.colores.outlineVariant, width: 2);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          tickCount: 2,
          // transparent no es un color de la paleta: oculta la escala fija del radar.
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
          radarBorderData: rejilla,
          gridBorderData: rejilla,
          tickBorderData: rejilla,
          titlePositionPercentageOffset: 0.18,
          getTitle: (indice, _) {
            final tipo = tiposRiasec[indice];
            return RadarChartTitle(
              text: '',
              children: [
                TextSpan(
                  text: tipo.nombre(context.t),
                  style: SendaTexto.titulo(context, size: 12, color: context.acentos.texto(tipo.acento)),
                ),
              ],
            );
          },
          dataSets: [
            // Fija la escala en 0–100 (no se dibuja).
            RadarDataSet(
              dataEntries: List.filled(6, const RadarEntry(value: 100)),
              fillColor: Colors.transparent,
              borderColor: Colors.transparent,
              borderWidth: 0,
              entryRadius: 0,
            ),
            RadarDataSet(
              dataEntries: [for (final t in tiposRiasec) RadarEntry(value: puntajes[t.letra]!)],
              fillColor: context.colores.primary.withValues(alpha: 0.2),
              borderColor: context.colores.primary,
              borderWidth: 3,
              entryRadius: 0,
            ),
          ],
        ),
      ),
    );
  }
}
