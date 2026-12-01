import 'package:flutter/material.dart';

import '../core/formato.dart';
import '../core/tema.dart';
import '../core/widgets.dart';
import '../models/oferta.dart';
import '../tema/tema_app.dart';

const presupuestoMaximo = 2000.0;

/// Carreras que se pueden filtrar (coinciden con el campo `carrera` de D4).
const _carreras = <String>[
  'Psicología Clínica',
  'Marketing',
  'Ingeniería en Sistemas de Información',
  'Derecho',
  'Contabilidad',
  'Agroecología',
  'Mecánica Automotriz',
  'Procesamiento de Alimentos',
  'Educación Básica',
  'Promoción Social Comunitaria',
  'Gestión Cultural',
];

/// Panel con los filtros de «¿Dónde estudiar?». Sin estado: el filtro vive en la
/// pantalla (lo necesita para pedir la lista) y cada cambio se avisa con [alCambiar].
class PanelFiltros extends StatelessWidget {
  const PanelFiltros({super.key, required this.filtro, required this.alCambiar});

  final FiltroOfertas filtro;
  final ValueChanged<FiltroOfertas> alCambiar;

  @override
  Widget build(BuildContext context) {
    final rotulo = SendaTexto.cuerpo(size: 12, peso: 900, color: context.colores.onSurfaceVariant);
    return TarjetaSenda(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Carrera', style: rotulo),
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
              const DropdownMenuItem<String?>(value: null, child: Text('Todas las carreras')),
              for (final c in _carreras) DropdownMenuItem<String?>(value: c, child: Text(c)),
            ],
            onChanged: (valor) => alCambiar(filtro.copiar(carrera: valor)),
          ),
          const SizedBox(height: 14),
          SliderPresupuesto(
            valor: filtro.presupuesto,
            alSoltar: (v) => alCambiar(filtro.copiar(presupuesto: v)),
          ),
          Text('Tipo de institución', style: rotulo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (texto, valor) in const [
                ('Pública', 'publica'),
                ('Particular', 'particular'),
                ('Instituto', 'instituto'),
              ])
                ChipFiltro(
                  texto: texto,
                  activo: filtro.tipo == valor,
                  alTocar: () => alCambiar(filtro.copiar(tipo: filtro.tipo == valor ? null : valor)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Modalidad', style: rotulo),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final valor in const ['Presencial', 'En línea'])
                ChipFiltro(
                  texto: valor,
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
                'Presupuesto por semestre',
                style: SendaTexto.cuerpo(size: 12, peso: 900, color: context.colores.onSurfaceVariant),
              ),
            ),
            Text(
              sinLimite ? 'Sin límite' : 'Hasta ${usd(_valor)}',
              style: SendaTexto.cuerpo(size: 14, peso: 800, color: context.colores.primary),
            ),
          ],
        ),
        Slider(
          value: _valor,
          min: 0,
          max: presupuestoMaximo,
          divisions: 20,
          label: sinLimite ? 'Sin límite' : usd(_valor),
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
