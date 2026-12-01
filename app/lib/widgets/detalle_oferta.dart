import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/formato.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/oferta.dart';
import 'boton_guardar.dart';
import 'oferta_comun.dart';
import '../tema/tema_app.dart';

/// Contenido del detalle con datos. Sin estado: muestra la oferta que le pasa la pantalla.
class DetalleOfertaCuerpo extends StatelessWidget {
  const DetalleOfertaCuerpo({super.key, required this.oferta, required this.alGuardar});
  final Oferta oferta;
  final Future<void> Function() alGuardar;

  String get _bus {
    final min = oferta.busCostoMin;
    final max = oferta.busCostoMax;
    if (min == null || max == null) return 'Consultar';
    if (max == 0) return 'Sin viaje';
    return 'USD ${min.toStringAsFixed(0)} a ${max.toStringAsFixed(0)} por trayecto';
  }

  @override
  Widget build(BuildContext context) {
    final costo = oferta.costoSemestre;
    final total = oferta.costoEstimado;
    final distancia = oferta.distanciaKm;
    final tiempo = oferta.tiempoBusMin;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EtiquetaTipoOferta(oferta.tipo),
              const SizedBox(height: 10),
              Text(oferta.institucion, style: SendaTexto.titulo(size: 24)),
              const SizedBox(height: 4),
              Text(oferta.carrera, style: SendaTexto.cuerpo(size: 17, peso: 800, color: context.colores.primary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Etiqueta(
                    oferta.modalidad ?? 'Modalidad: consultar',
                    fondo: context.colores.secondaryContainer,
                    color: context.colores.onSecondaryContainer,
                    icono: Icons.school_outlined,
                  ),
                  Etiqueta(
                    oferta.duracionSemestres == null ? 'Semestres: consultar' : '${oferta.duracionSemestres} semestres',
                    fondo: context.colores.secondaryContainer,
                    color: context.colores.onSecondaryContainer,
                    icono: Icons.schedule_rounded,
                  ),
                  if (oferta.descuentoPaltas != null)
                    Etiqueta(
                      '${oferta.descuentoPaltas} % desc. Paltas',
                      fondo: context.acentos.fondo(Acento.amarillo),
                      color: context.acentos.texto(Acento.amarillo),
                      icono: Icons.local_offer_outlined,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              BotonGuardar(guardada: oferta.guardada, alPresionar: alGuardar),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cuánto cuesta', style: SendaTexto.titulo(size: 18)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: CifraCosto(
                      titulo: 'Por semestre',
                      valor: costo == null ? 'Consultar' : usd(costo),
                      destacado: costo == 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CifraCosto(
                      titulo: 'Carrera completa (estimado)',
                      valor: total == null ? 'Consultar' : usd(total),
                      destacado: total == 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Solo colegiatura (costo × semestres): no incluye transporte, vivienda ni materiales.',
                style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TarjetaSenda(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cómo llegar desde Catacocha', style: SendaTexto.titulo(size: 18)),
              const SizedBox(height: 10),
              FilaDato(icono: Icons.place_outlined, titulo: 'Ciudad', valor: oferta.ciudad),
              FilaDato(
                icono: Icons.route_outlined,
                titulo: 'Distancia',
                valor: distancia == null ? 'Consultar' : (distancia == 0 ? 'En Catacocha' : kilometros(distancia)),
              ),
              FilaDato(
                icono: Icons.directions_bus_outlined,
                titulo: 'Tiempo en bus',
                valor: tiempo == null ? 'Consultar' : (tiempo == 0 ? 'Sin viaje' : duracionBus(tiempo)),
              ),
              FilaDato(icono: Icons.payments_outlined, titulo: 'Costo del bus', valor: _bus),
            ],
          ),
        ),
        if (oferta.nota != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: context.acentos.fondo(Acento.amarillo), borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: context.acentos.texto(Acento.amarillo)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    oferta.nota!,
                    style: SendaTexto.cuerpo(size: 13, peso: 700, color: context.acentos.texto(Acento.amarillo)),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Fuente: ${oferta.fuente} · consultado en ${oferta.fechaConsulta}. Confirma costos y cupos en la institución.',
            textAlign: TextAlign.center,
            style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class FilaDato extends StatelessWidget {
  const FilaDato({super.key, required this.icono, required this.titulo, required this.valor});
  final IconData icono;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: context.colores.secondaryContainer, borderRadius: BorderRadius.circular(10)),
            child: Icon(icono, size: 19, color: context.colores.onSecondaryContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(titulo, style: SendaTexto.cuerpo(size: 14, peso: 700, color: context.colores.onSurfaceVariant)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(valor, textAlign: TextAlign.right, style: SendaTexto.cuerpo(size: 14, peso: 800)),
          ),
        ],
      ),
    );
  }
}

/// Esqueleto (shimmer) del detalle mientras carga.
class EsqueletoDetalle extends StatelessWidget {
  const EsqueletoDetalle({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bloque(double alto) => Container(
      height: alto,
      decoration: BoxDecoration(color: context.colores.surfaceContainerLow, borderRadius: BorderRadius.circular(20)),
    );

    return Shimmer.fromColors(
      baseColor: context.colores.outlineVariant,
      highlightColor: context.colores.surface,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [bloque(150), const SizedBox(height: 14), bloque(130), const SizedBox(height: 14), bloque(170)],
      ),
    );
  }
}
