import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../screens/steven/detalle_oferta_screen.dart';
import '../../screens/steven/donde_estudiar_screen.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../datos/motor.dart';
import '../estado.dart';
import 'principal.dart';
import 'sesion.dart';

void abrirDondeEstudiar(BuildContext context) {
  final estado = Senda.de(context);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DondeEstudiarScreen(api: estado.api, servicio: estado.ofertas),
    ),
  );
}

/// «Tu lado social e investigador… En la sesión 2 elegiste «…».»
String explicar(BuildContext context, Recomendacion r) {
  final estado = Senda.de(context);
  final lados = [for (final l in estado.motor.coincidencias(r.carrera)) tipoPorLetra(l).adjetivo(context.t)];
  final respuesta = estado.motor.respuestaQueExplica(r.carrera);
  return [
    switch (lados) {
      [final a, final b] => context.t.appPorQue(a, b),
      [final a] => context.t.appPorQueUno(a),
      _ => context.t.appPorQueCerca,
    },
    if (respuesta != null) context.t.appElegiste(respuesta.sesion, respuesta.opcion.texto.en_(context.idioma)),
    if (!r.alAlcance) context.t.appFueraDeAlcance,
  ].join(' ');
}

String _duracion(BuildContext context, int? semestres) =>
    semestres == null ? context.t.appDuracionConsultar : context.t.semestres(semestres);

/// Pantalla 6 del prototipo: las tres carreras más afines.
class Carreras extends StatelessWidget {
  const Carreras({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final top = estado.motor.top3;
    final hijos = <Widget>[
      if (top.isNotEmpty && estado.motor.sesionesTerminadas < 5)
        Align(
          alignment: Alignment.centerLeft,
          child: Etiqueta(
            context.t.preliminar,
            fondo: context.acentos.fondo(Acento.amarillo),
            color: context.acentos.texto(Acento.amarillo),
          ),
        ),
      const SizedBox(height: 8),
      Text(context.t.appCarrerasTitulo, style: SendaTexto.titulo(context, size: 28)),
      const SizedBox(height: 14),
      if (top.isEmpty) ...[
        EstadoMensaje(
          mostrarBrote: true,
          titulo: context.t.appCarrerasVacioTitulo,
          detalle: context.t.appCarrerasVacioDetalle,
        ),
        BotonSenda(context.t.appEmpezarSesion, alTocar: () => abrirSesion(context, estado.motor.sesionActual ?? 5)),
        const SizedBox(height: 14),
      ],
      for (var i = 0; i < top.length; i++) ...[
        _Tarjeta(puesto: i + 1, recomendacion: top[i]),
        const SizedBox(height: 18),
      ],
      BotonSenda(context.t.appVerDondeEstudiar, secundario: true, alTocar: () => abrirDondeEstudiar(context)),
      const SizedBox(height: 14),
      Text(
        context.t.appAvisoOrientacion,
        textAlign: TextAlign.center,
        style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        for (final hijo in hijos)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox(width: double.infinity, child: hijo),
            ),
          ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.puesto, required this.recomendacion});
  final int puesto;
  final Recomendacion recomendacion;

  @override
  Widget build(BuildContext context) {
    final carrera = recomendacion.carrera;
    final (icono, acento) = estiloCarrera[carrera.id]!;
    return TarjetaSenda(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Ficha(puesto: puesto, recomendacion: recomendacion),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.acentos.fondo(acento),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icono, size: 30, color: context.acentos.texto(acento)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(carrera.nombre.en_(context.idioma), style: SendaTexto.titulo(context, size: 19)),
                    Text(
                      context.t.appPuestoSemestres(puesto, _duracion(context, carrera.semestres)),
                      style: SendaTexto.cuerpo(size: 13, peso: 800, color: context.colores.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${recomendacion.afinidad}%',
                style: SendaTexto.titulo(context, size: 26, color: context.colores.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: recomendacion.afinidad / 100,
              minHeight: 14,
              color: Color.alphaBlend(
                context.colores.primary.withValues(alpha: 0.65),
                context.colores.surfaceContainerLow,
              ),
              backgroundColor: context.colores.secondaryContainer,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: context.colores.surface, borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BroteAvatar(tamano: 36),
                const SizedBox(width: 12),
                Expanded(child: Text(explicar(context, recomendacion), style: SendaTexto.cuerpo(size: 14, peso: 700))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pantalla 7 del prototipo: la ficha de una carrera.
class Ficha extends StatelessWidget {
  const Ficha({super.key, required this.puesto, required this.recomendacion});
  final int puesto;
  final Recomendacion recomendacion;

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final carrera = recomendacion.carrera;
    final acento = estiloCarrera[carrera.id]!.$2;
    final fondo = context.acentos.fondo(acento);
    final tinta = context.acentos.texto(acento);
    final ofertas = estado.catalogo.ofertasDe(carrera, context.idioma);

    Widget dato(String valor, String titulo) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.colores.surfaceContainerLow.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(valor, style: SendaTexto.titulo(context, size: 22, color: tinta)),
            ),
            const SizedBox(height: 4),
            Text(titulo, style: SendaTexto.cuerpo(size: 12, peso: 800, color: tinta)),
          ],
        ),
      ),
    );

    Widget enColumna(Widget hijo) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SizedBox(width: double.infinity, child: hijo),
      ),
    );

    return Scaffold(
      bottomNavigationBar: BarraSenda(
        actual: 3,
        alElegir: (i) {
          Navigator.of(context).popUntil((r) => r.isFirst);
          elegirPestana(context, i);
        },
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: enColumna(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: context.colores.surfaceContainerLow,
                          foregroundColor: context.colores.onSurface,
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: Text(context.t.appMisCarreras),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.t.appFichaPuesto(puesto),
                        style: SendaTexto.cuerpo(size: 13, peso: 900, color: tinta).copyWith(letterSpacing: 1),
                      ),
                      Text(
                        carrera.nombre.en_(context.idioma),
                        style: SendaTexto.titulo(context, size: 34, color: tinta),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          dato('${recomendacion.afinidad}%', context.t.afinidad),
                          const SizedBox(width: 10),
                          dato(
                            carrera.semestres == null ? '?' : '${carrera.semestres}',
                            context.t.semestresRotulo(carrera.semestres ?? 2),
                          ),
                          const SizedBox(width: 10),
                          dato(carrera.codigo.split('').join('·'), context.t.perfilIdeal),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: enColumna(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.acentos.fondo(Acento.amarillo),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BroteAvatar(tamano: 46),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.t.broteDicePorQue,
                                style: SendaTexto.titulo(
                                  context,
                                  size: 16,
                                  color: context.acentos.texto(Acento.amarillo),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                explicar(context, recomendacion),
                                style: SendaTexto.cuerpo(
                                  size: 14,
                                  peso: 700,
                                  color: context.acentos.texto(Acento.amarillo),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TarjetaSenda(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t.queSeEstudia, style: SendaTexto.titulo(context, size: 18)),
                        for (final tema in carrera.temas(context.idioma))
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: context.colores.primaryContainer,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.check_rounded, size: 18, color: context.colores.onPrimaryContainer),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(tema, style: SendaTexto.cuerpo(size: 15, peso: 700))),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TarjetaSenda(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t.dondeSeEstudiaLoja, style: SendaTexto.titulo(context, size: 18)),
                        const SizedBox(height: 4),
                        for (final oferta in ofertas)
                          Material(
                            type: MaterialType.transparency,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: context.acentos.fondo(Acento.durazno),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.place_outlined, color: context.acentos.texto(Acento.durazno)),
                              ),
                              title: Text(oferta.institucion, style: SendaTexto.cuerpo(size: 15, peso: 800)),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DetalleOfertaScreen(
                                    oferta: oferta.copiar(guardada: estado.datos.ofertasGuardadas.contains(oferta.id)),
                                    api: estado.api,
                                    servicio: estado.ofertas,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.t.appAvisoOrientacion,
                    textAlign: TextAlign.center,
                    style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
