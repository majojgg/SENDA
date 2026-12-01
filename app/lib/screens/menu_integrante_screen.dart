import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets.dart';
import 'integrantes.dart';
import '../tema/tema_app.dart';

/// «Mis 2 pantallas»: el menú de cada integrante, con sus dos pantallas de la Fase I.
class MenuIntegranteScreen extends StatelessWidget {
  const MenuIntegranteScreen({super.key, required this.integrante});

  final Integrante integrante;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            if (Navigator.of(context).canPop())
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Volver',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.arrow_back_rounded, color: context.colores.onSecondaryContainer),
                ),
              ),
            const Center(child: BroteAvatar(tamano: 96)),
            const SizedBox(height: 12),
            Text(
              '${integrante.nombre.split(' ').first} · mis 2 pantallas',
              textAlign: TextAlign.center,
              style: SendaTexto.titulo(size: 28, color: context.acentos.texto(integrante.acento)),
            ),
            const SizedBox(height: 4),
            Text(
              '${integrante.nombre} · ${integrante.rol}',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            for (var i = 0; i < integrante.pantallas.length; i++) ...[
              _Tarjeta(numero: i + 1, integrante: integrante, pantalla: integrante.pantallas[i]),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 6),
            Text(
              'En cada pantalla, el ícono del frasco cambia el modo de la API: '
              'con datos, carga lenta, error de conexión y sin datos. Así grabas los cuatro estados.',
              textAlign: TextAlign.center,
              style: SendaTexto.cuerpo(size: 12, color: context.colores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.numero, required this.integrante, required this.pantalla});

  final int numero;
  final Integrante integrante;
  final PantallaDemo pantalla;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: pantalla.construir)),
      child: TarjetaSenda(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: context.acentos.fondo(integrante.acento), borderRadius: BorderRadius.circular(16)),
              child: Icon(pantalla.icono, color: context.acentos.texto(integrante.acento)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PANTALLA $numero DE 2',
                    style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.acentos.texto(integrante.acento)),
                  ),
                  Text(pantalla.titulo, style: SendaTexto.titulo(size: 19)),
                  Text(pantalla.detalle, style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.colores.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
