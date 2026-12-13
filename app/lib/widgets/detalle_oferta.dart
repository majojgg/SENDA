import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/formato.dart';
import '../core/idioma.dart';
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

  String _bus(BuildContext context) {
    final min = oferta.busCostoMin;
    final max = oferta.busCostoMax;
    if (min == null || max == null) return context.t.consultar;
    if (max == 0) return context.t.sinViaje;
    return context.t.busPorTrayecto(entero(min, context.idioma), entero(max, context.idioma));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final idioma = context.idioma;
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
              Text(oferta.institucion, style: SendaTexto.titulo(context, size: 24)),
              const SizedBox(height: 4),
              Text(oferta.carrera, style: SendaTexto.cuerpo(size: 17, peso: 800, color: context.colores.primary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Etiqueta(
                    textoModalidad(t, oferta.modalidad),
                    fondo: context.colores.secondaryContainer,
                    color: context.colores.onSecondaryContainer,
                    icono: Icons.school_outlined,
                  ),
                  Etiqueta(
                    oferta.duracionSemestres == null ? t.semestresConsultar : t.semestres(oferta.duracionSemestres!),
                    fondo: context.colores.secondaryContainer,
                    color: context.colores.onSecondaryContainer,
                    icono: Icons.schedule_rounded,
                  ),
                  if (oferta.descuentoPaltas != null)
                    Etiqueta(
                      t.descuentoPaltas(oferta.descuentoPaltas!),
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
              Text(t.cuantoCuesta, style: SendaTexto.titulo(context, size: 18)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: CifraCosto(
                      titulo: t.porSemestre,
                      valor: costo == null ? t.consultar : usd(costo, idioma),
                      destacado: costo == 0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CifraCosto(
                      titulo: t.carreraCompleta,
                      valor: total == null ? t.consultar : usd(total, idioma),
                      destacado: total == 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                t.soloColegiatura,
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
              Text(t.comoLlegar, style: SendaTexto.titulo(context, size: 18)),
              const SizedBox(height: 10),
              FilaDato(icono: Icons.place_outlined, titulo: t.ciudad, valor: oferta.ciudad),
              FilaDato(
                icono: Icons.route_outlined,
                titulo: t.distancia,
                valor: distancia == null ? t.consultar : (distancia == 0 ? t.enCatacocha : kilometros(distancia, idioma)),
              ),
              FilaDato(
                icono: Icons.directions_bus_outlined,
                titulo: t.tiempoBus,
                valor: tiempo == null ? t.consultar : (tiempo == 0 ? t.sinViaje : duracionBus(tiempo)),
              ),
              FilaDato(icono: Icons.payments_outlined, titulo: t.costoBus, valor: _bus(context)),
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
            t.fuenteConsultado(oferta.fuente, mesConsulta(oferta.fechaConsulta, idioma)),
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
