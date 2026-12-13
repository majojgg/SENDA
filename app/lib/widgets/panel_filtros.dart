import 'package:flutter/material.dart';

import '../core/formato.dart';
import '../core/idioma.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/oferta.dart';
import 'oferta_comun.dart';
import '../tema/tema_app.dart';

const presupuestoMaximo = 2000.0;

/// Panel con los filtros de «¿Dónde estudiar?». Sin estado: el filtro vive en la
/// pantalla (lo necesita para pedir la lista) y cada cambio se avisa con [alCambiar].
class PanelFiltros extends StatelessWidget {
  const PanelFiltros({super.key, required this.filtro, required this.carreras, required this.alCambiar});

  final FiltroOfertas filtro;

  /// Carreras del filtro; llegan de la API en el idioma activo (GET /ofertas → carreras_filtro).
  final List<String> carreras;
  final ValueChanged<FiltroOfertas> alCambiar;

  @override
  Widget build(BuildContext context) {
    final rotulo = SendaTexto.cuerpo(size: 12, peso: 900, color: context.colores.onSurfaceVariant);
    return TarjetaSenda(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t.carrera, style: rotulo),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            initialValue: filtro.carrera,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: context.colores.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.colores.outlineVariant, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: context.colores.outlineVariant, width: 2),
              ),
            ),
            style: SendaTexto.cuerpo(size: 15, peso: 700, color: context.colores.onSurface),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(context.t.todasCarreras)),
              for (final c in carreras) DropdownMenuItem<String?>(value: c, child: Text(c)),
            ],
            onChanged: (valor) => alCambiar(filtro.copiar(carrera: valor)),
          ),
          const SizedBox(height: 14),
          SliderPresupuesto(
            valor: filtro.presupuesto,
            alSoltar: (v) => alCambiar(filtro.copiar(presupuesto: v)),
          ),
          Text(context.t.tipoInstitucion, style: rotulo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (texto, valor) in [
                (context.t.tipoPublica, 'publica'),
                (context.t.tipoParticular, 'particular'),
                (context.t.tipoInstituto, 'instituto'),
              ])
                ChipFiltro(
                  texto: texto,
                  activo: filtro.tipo == valor,
                  alTocar: () => alCambiar(filtro.copiar(tipo: filtro.tipo == valor ? null : valor)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(context.t.modalidad, style: rotulo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final valor in const ['Presencial', 'En línea'])
                ChipFiltro(
                  texto: textoModalidad(context.t, valor),
                  activo: filtro.modalidad == valor,
                  alTocar: () => alCambiar(filtro.copiar(modalidad: filtro.modalidad == valor ? null : valor)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Slider del presupuesto. Tiene estado propio: la posición mientras se arrastra solo
/// le importa a él, así que moverlo ya no reconstruye la pantalla ni las tarjetas.
/// Al soltar avisa al padre con [alSoltar] (null = sin límite).
class SliderPresupuesto extends StatefulWidget {
  const SliderPresupuesto({super.key, required this.valor, required this.alSoltar});

  /// Presupuesto del filtro actual (configuración que manda el padre).
  final double? valor;
  final ValueChanged<double?> alSoltar;

  @override
  State<SliderPresupuesto> createState() => _SliderPresupuestoState();
}

class _SliderPresupuestoState extends State<SliderPresupuesto> {
  late double _valor = widget.valor ?? presupuestoMaximo;

  @override
  void didUpdateWidget(SliderPresupuesto viejo) {
    super.didUpdateWidget(viejo);
    // Si el padre cambia el filtro (por ejemplo «Quitar filtros»), el slider se sincroniza.
    if (widget.valor != viejo.valor) _valor = widget.valor ?? presupuestoMaximo;
  }

  @override
  Widget build(BuildContext context) {
    final sinLimite = _valor >= presupuestoMaximo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                context.t.presupuestoSemestre,
                style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.colores.onSurfaceVariant),
              ),
            ),
            Text(
              sinLimite ? context.t.sinLimite : context.t.hastaMonto(usd(_valor, context.idioma)),
              style: SendaTexto.cuerpo(size: 14, peso: 800, color: context.colores.primary),
            ),
          ],
        ),
        Slider(
          value: _valor,
          min: 0,
          max: presupuestoMaximo,
          divisions: 20,
          label: sinLimite ? context.t.sinLimite : usd(_valor, context.idioma),
          onChanged: (v) => setState(() => _valor = v),
          onChangeEnd: (v) => widget.alSoltar(v >= presupuestoMaximo ? null : v),
        ),
      ],
    );
  }
}

/// Chip de filtro (tipo o modalidad). Antes era el método `_chip()` de la pantalla.
class ChipFiltro extends StatelessWidget {
  const ChipFiltro({super.key, required this.texto, required this.activo, required this.alTocar});

  final String texto;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(texto),
      selected: activo,
      onSelected: (_) => alTocar(),
      showCheckmark: false,
      labelStyle: SendaTexto.cuerpo(size: 13, peso: 800, color: activo ? context.colores.onPrimary : context.colores.onSurface),
      backgroundColor: context.colores.surfaceContainerLow,
      selectedColor: context.colores.primary,
      side: BorderSide(color: context.colores.outlineVariant, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
