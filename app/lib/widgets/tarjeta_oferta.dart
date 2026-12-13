import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/formato.dart';
import '../core/idioma.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/oferta.dart';
import 'oferta_comun.dart';
import '../tema/tema_app.dart';

/// Tarjeta de una oferta en la lista. Sin estado: todo llega por el constructor
/// y el toque se avisa al padre con [alTocar].
class TarjetaOferta extends StatelessWidget {
  const TarjetaOferta({super.key, required this.oferta, required this.alTocar});
  final Oferta oferta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final costo = oferta.costoSemestre;
    final total = oferta.costoEstimado;
    final distancia = oferta.distanciaKm;
    final bus = oferta.tiempoBusMin;
    final t = context.t;
    final idioma = context.idioma;

    final lugar = StringBuffer(oferta.ciudad);
    if (distancia == null) {
      lugar.write(' · ${t.distanciaConsultar}');
    } else if (distancia == 0) {
      lugar.write(' · ${t.sinViajeMinuscula}');
    } else {
      lugar.write(' · ${kilometros(distancia, idioma)}');
      if (bus != null) lugar.write(' · ${t.enBus(duracionBus(bus))}');
    }

    return TarjetaSenda(
      onTap: alTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(oferta.institucion, style: SendaTexto.titulo(context, size: 17))),
              const SizedBox(width: 8),
              EtiquetaTipoOferta(oferta.tipo),
            ],
          ),
          const SizedBox(height: 4),
          Text(oferta.carrera, style: SendaTexto.cuerpo(size: 15, peso: 800, color: context.colores.primary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.place_outlined, size: 16, color: context.colores.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  lugar.toString(),
                  style: SendaTexto.cuerpo(size: 13, peso: 700, color: context.colores.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
              if (oferta.duracionSemestres != null)
                Etiqueta(
                  t.semestres(oferta.duracionSemestres!),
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
              if (oferta.guardada)
                Etiqueta(
                  t.enMisOpciones,
                  fondo: context.colores.primaryContainer,
                  color: context.colores.primary,
                  icono: Icons.bookmark_rounded,
                ),
            ],
          ),
          const SizedBox(height: 12),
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
          if (oferta.nota != null) ...[
            const SizedBox(height: 10),
            Text(oferta.nota!, style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

/// Esqueleto (shimmer) de una tarjeta mientras carga.
class EsqueletoTarjetaOferta extends StatelessWidget {
  const EsqueletoTarjetaOferta({super.key});

  @override
  Widget build(BuildContext context) {
    Widget barra(double ancho, double alto) => Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(color: context.colores.surfaceContainerLow, borderRadius: BorderRadius.circular(8)),
    );

    return Shimmer.fromColors(
      baseColor: context.colores.outlineVariant,
      highlightColor: context.colores.surface,
      child: TarjetaSenda(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            barra(200, 18),
            const SizedBox(height: 10),
            barra(140, 14),
            const SizedBox(height: 12),
            barra(double.infinity, 12),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: barra(double.infinity, 56)),
                const SizedBox(width: 10),
                Expanded(child: barra(double.infinity, 56)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
