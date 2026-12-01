import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/formato.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/oferta.dart';
import 'oferta_comun.dart';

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

    final lugar = StringBuffer(oferta.ciudad);
    if (distancia == null) {
      lugar.write(' · distancia: consultar');
    } else if (distancia == 0) {
      lugar.write(' · sin viaje');
    } else {
      lugar.write(' · ${kilometros(distancia)}');
      if (bus != null) lugar.write(' · ${duracionBus(bus)} en bus');
    }

    return TarjetaSenda(
      onTap: alTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(oferta.institucion, style: SendaTexto.titulo(size: 17))),
              const SizedBox(width: 8),
              EtiquetaTipoOferta(oferta.tipo),
            ],
          ),
          const SizedBox(height: 4),
          Text(oferta.carrera, style: SendaTexto.cuerpo(size: 15, peso: 800, color: SendaColores.hoja)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: SendaColores.textoSuave),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  lugar.toString(),
                  style: SendaTexto.cuerpo(size: 13, peso: 700, color: SendaColores.textoSuave),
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
                oferta.modalidad ?? 'Modalidad: consultar',
                fondo: SendaColores.menta,
                color: SendaColores.bosque,
                icono: Icons.school_outlined,
              ),
              if (oferta.duracionSemestres != null)
                Etiqueta(
                  '${oferta.duracionSemestres} semestres',
                  fondo: SendaColores.menta,
                  color: SendaColores.bosque,
                  icono: Icons.schedule_rounded,
                ),
              if (oferta.descuentoPaltas != null)
                Etiqueta(
                  '${oferta.descuentoPaltas} % desc. Paltas',
                  fondo: SendaColores.amarillo,
                  color: SendaColores.amarilloOscuro,
                  icono: Icons.local_offer_outlined,
                ),
              if (oferta.guardada)
                const Etiqueta(
                  'En mis opciones',
                  fondo: SendaColores.verdeSuave,
                  color: SendaColores.hoja,
                  icono: Icons.bookmark_rounded,
                ),
            ],
          ),
          const SizedBox(height: 12),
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
          if (oferta.nota != null) ...[
            const SizedBox(height: 10),
            Text(oferta.nota!, style: SendaTexto.cuerpo(size: 12, color: SendaColores.textoSuave)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
    );

    return Shimmer.fromColors(
      baseColor: SendaColores.borde,
      highlightColor: SendaColores.crema,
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
