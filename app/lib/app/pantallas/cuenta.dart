import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/idioma.dart';
import '../../core/riasec.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../estado.dart';

/// Datos de la cuenta, idioma, resumen para el DECE y borrado.
class Cuenta extends StatelessWidget {
  const Cuenta({super.key});

  String _resumen(BuildContext context) {
    final estado = Senda.de(context);
    final puntajes = estado.motor.puntajes;
    return [
      context.t.appResumenTitulo(estado.datos.codigo),
      context.t.appResumenSesiones(estado.motor.sesionesTerminadas),
      if (puntajes != null) tiposRiasec.map((t) => '${t.nombre(context.t)} ${puntajes[t.letra]!.round()}').join(' · '),
      for (final r in estado.motor.top3) '${r.carrera.nombre.en_(context.idioma)} ${r.afinidad}%',
      context.t.appAvisoOrientacion,
    ].join('\n');
  }

  Future<void> _borrar(BuildContext context) async {
    final datos = Senda.de(context).datos;
    final navegador = Navigator.of(context);
    final seguro = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.t.appBorrarDatos),
        content: Text(context.t.appBorrarPregunta),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.t.appCancelar)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(context.t.appBorrar)),
        ],
      ),
    );
    if (seguro != true) return;
    navegador.popUntil((r) => r.isFirst);
    await datos.borrarTodo();
  }

  @override
  Widget build(BuildContext context) {
    final estado = Senda.de(context);
    final datos = estado.datos;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                EncabezadoPantalla(titulo: context.t.appMiCuenta),
                const SizedBox(height: 16),
                TarjetaSenda(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(datos.nombre ?? '', style: SendaTexto.titulo(context, size: 22)),
                      Text(
                        datos.correo ?? '',
                        style: SendaTexto.cuerpo(size: 14, color: context.colores.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text(context.t.appCodigo(datos.codigo), style: SendaTexto.cuerpo(size: 14, peso: 800)),
                      const SizedBox(height: 8),
                      Text(
                        context.t.appPrivacidad,
                        style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                BotonSenda(
                  context.t.appCopiarResumen,
                  alTocar: () async {
                    final mensajero = ScaffoldMessenger.of(context);
                    final aviso = context.t.appResumenCopiado;
                    await Clipboard.setData(ClipboardData(text: _resumen(context)));
                    mensajero.showSnackBar(SnackBar(content: Text(aviso)));
                  },
                ),
                const SizedBox(height: 14),
                BotonSenda(context.t.appApoyo, secundario: true, alTocar: () => mostrarApoyo(context)),
                const SizedBox(height: 14),
                BotonSenda(
                  context.t.appCerrarSesion,
                  secundario: true,
                  alTocar: () async {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    estado.pestana.value = 0;
                    await datos.salir();
                  },
                ),
                const SizedBox(height: 18),
                TextButton(
                  onPressed: () => _borrar(context),
                  style: TextButton.styleFrom(foregroundColor: context.colores.error),
                  child: Text(context.t.appBorrarDatos),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
