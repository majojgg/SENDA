import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../models/reto.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../estado.dart';
import 'sesion.dart';

/// Pantalla 3 del prototipo: saludo, reto rápido y el camino de las cinco sesiones.
class Inicio extends StatelessWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final motor = estado.motor;
    final hechas = motor.sesionesTerminadas;
    return Column(
      children: [
        _Cabecera(racha: estado.datos.racha(), xp: motor.xp),
        Divider(height: 2, thickness: 2, color: context.colores.outlineVariant),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            children: [
              for (final hijo in [
                const _Saludo(),
                const SizedBox(height: 18),
                const _RetoRapido(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: Text(context.t.appTuSenda, style: SendaTexto.titulo(context, size: 20))),
                    Text(
                      context.t.appNDeTotal(hechas, 5),
                      style: SendaTexto.cuerpo(size: 13, peso: 800, color: context.colores.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const _Camino(),
              ])
                Center(
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: hijo),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.racha, required this.xp});
  final int racha;
  final int xp;

  @override
  Widget build(BuildContext context) {
    Widget pildora(IconData icono, int valor, Acento acento, String etiqueta) => Semantics(
      label: etiqueta,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: context.acentos.fondo(acento), borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 18, color: context.acentos.texto(acento)),
            const SizedBox(width: 4),
            Text(
              '$valor',
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
              style: SendaTexto.cuerpo(size: 14, peso: 900, color: context.acentos.texto(acento)),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                context.t.marca,
                style: SendaTexto.titulo(
                  context,
                  size: 24,
                  color: context.colores.primary,
                ).copyWith(letterSpacing: 1.5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          pildora(Icons.local_fire_department_outlined, racha, Acento.durazno, context.t.appRacha(racha)),
          const SizedBox(width: 8),
          pildora(Icons.star_border_rounded, xp, Acento.amarillo, context.t.appPuntos(xp)),
          const SizedBox(width: 4),
          const BotonApoyo(),
        ],
      ),
    );
  }
}

class _Saludo extends StatelessWidget {
  const _Saludo();

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final actual = estado.motor.sesionActual;
    final hechas = estado.motor.sesionesTerminadas;
    final fondo = context.colores.primaryContainer;
    final tinta = context.colores.onPrimaryContainer;
    final estrecho = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 340;
    return GestureDetector(
      onTap: actual == null ? () => estado.pestana.value = 2 : () => abrirSesion(context, actual),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: sombraDe(context, fondo), offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t.appHola(estado.datos.nombre ?? ''),
                    style: SendaTexto.titulo(context, size: 25, color: tinta),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    actual == null
                        ? context.t.appSendaCompleta
                        : context.t.appHoyToca(
                            estado.catalogo.sesiones[actual - 1].titulo.en_(context.idioma).toLowerCase(),
                          ),
                    style: SendaTexto.cuerpo(size: 14, peso: 700, color: tinta),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (var i = 0; i < 5; i++)
                        Icon(
                          i < hechas ? Icons.eco_rounded : Icons.eco_outlined,
                          size: 24,
                          color: i < hechas ? context.colores.primary : context.colores.primary.withValues(alpha: 0.45),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(context.t.appBroteCrece(hechas, 5), style: SendaTexto.cuerpo(size: 12, peso: 800, color: tinta)),
                ],
              ),
            ),
            if (!estrecho) ...[const SizedBox(width: 12), const BroteAvatar(tamano: 108)],
          ],
        ),
      ),
    );
  }
}

/// El siguiente mini reto sin responder, contestable desde el inicio.
class _RetoRapido extends StatelessWidget {
  const _RetoRapido();

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    Reto? reto;
    for (final r in estado.catalogo.retos(context.idioma)) {
      if (!estado.datos.retos.containsKey(r.id)) {
        reto = r;
        break;
      }
    }
    if (reto == null) {
      return TarjetaSenda(
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, color: context.acentos.texto(Acento.lila)),
            const SizedBox(width: 10),
            Expanded(child: Text(context.t.appRetosListos, style: SendaTexto.cuerpo(size: 14, peso: 800))),
          ],
        ),
      );
    }
    final pendiente = reto;
    Future<void> elegir(OpcionReto o) async {
      estado.datos.retos[pendiente.id] = o.letra;
      estado.datos.marcarHoy();
      await estado.datos.guardar();
    }

    return TarjetaSenda(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 20, color: context.acentos.texto(Acento.lila)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  context.t.appRetoRapido,
                  style: SendaTexto.cuerpo(
                    size: 13,
                    peso: 900,
                    color: context.acentos.texto(Acento.lila),
                  ).copyWith(letterSpacing: 0.8),
                ),
              ),
              Etiqueta(
                context.t.appXp(5),
                fondo: context.acentos.fondo(Acento.amarillo),
                color: context.acentos.texto(Acento.amarillo),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(pendiente.enunciado, style: SendaTexto.titulo(context, size: 18)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, medidas) {
              // Dos columnas como en el prototipo; una sola si la letra es grande.
              final dos = medidas.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 260;
              final ancho = dos ? (medidas.maxWidth - 14) / 2 : medidas.maxWidth;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final (i, o) in pendiente.opciones.indexed)
                    SizedBox(
                      // Con un número impar de opciones, la última ocupa toda la fila.
                      width: i == pendiente.opciones.length - 1 && i.isEven ? medidas.maxWidth : ancho,
                      child: OpcionColor(
                        texto: o.texto,
                        acento: acentoRiasec(o.letra),
                        icono: iconoRiasec[o.letra]!,
                        vertical: true,
                        alTocar: () => elegir(o),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// El camino zigzagueante de las cinco sesiones.
class _Camino extends StatelessWidget {
  const _Camino();

  static const _desvios = [0.0, 0.45, 0.1, -0.45, 0.0];

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final actual = estado.motor.sesionActual;
    return Column(
      children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0)
            Align(
              alignment: Alignment((_desvios[i - 1] + _desvios[i]) / 2, 0),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: context.colores.outlineVariant, shape: BoxShape.circle),
                ),
              ),
            ),
          Align(
            alignment: Alignment(_desvios[i], 0),
            child: _Parada(
              numero: i + 1,
              titulo: estado.catalogo.sesiones[i].titulo.en_(context.idioma),
              terminada: estado.motor.sesionTerminada(i + 1),
              actual: actual == i + 1,
            ),
          ),
        ],
      ],
    );
  }
}

class _Parada extends StatelessWidget {
  const _Parada({required this.numero, required this.titulo, required this.terminada, required this.actual});
  final int numero;
  final String titulo;
  final bool terminada;
  final bool actual;

  @override
  Widget build(BuildContext context) {
    final abierta = terminada || actual;
    final fondo = terminada
        ? Color.alphaBlend(context.colores.primary.withValues(alpha: 0.65), context.colores.surface)
        : actual
        ? context.colores.primary
        : context.colores.outlineVariant;
    final estado = terminada
        ? context.t.appEstadoTerminada
        : actual
        ? context.t.appEstadoActual
        : context.t.appEstadoPendiente;
    return Semantics(
      button: true,
      label: '$titulo. $estado',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          if (abierta) {
            abrirSesion(context, numero);
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(context.t.appSesionBloqueada)));
          }
        },
        child: SizedBox(
          width: 190,
          child: Column(
            children: [
              Container(
                width: 92,
                height: 88,
                decoration: BoxDecoration(
                  color: fondo,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: sombraDe(context, fondo), offset: const Offset(0, 6))],
                ),
                child: Icon(
                  terminada
                      ? Icons.check_rounded
                      : actual
                      ? Icons.play_arrow_rounded
                      : Icons.lock_outline_rounded,
                  size: 40,
                  color: abierta ? context.colores.onPrimary : context.colores.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(titulo, textAlign: TextAlign.center, style: SendaTexto.titulo(context, size: 15)),
            ],
          ),
        ),
      ),
    );
  }
}
