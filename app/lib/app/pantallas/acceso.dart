import 'package:flutter/material.dart';

import '../../core/idioma.dart';
import '../../core/tema.dart';
import '../../core/widgets.dart';
import '../../tema/tema_app.dart';
import '../comunes.dart';
import '../estado.dart';

final _correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

InputDecoration _campo(BuildContext context, String pista, {String? error, Widget? icono}) {
  OutlineInputBorder borde(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: color, width: 2),
  );
  return InputDecoration(
    hintText: pista,
    errorText: error,
    errorMaxLines: 3,
    suffixIcon: icono,
    filled: true,
    fillColor: context.colores.surfaceContainerLow,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    enabledBorder: borde(context.colores.outlineVariant),
    focusedBorder: borde(context.colores.primary),
    errorBorder: borde(context.colores.error),
    focusedErrorBorder: borde(context.colores.error),
  );
}

/// Marco común: X, contenido desplazable y botón abajo.
class _Formulario extends StatelessWidget {
  const _Formulario({required this.progreso, required this.hijos, required this.boton});

  final double progreso;
  final List<Widget> hijos;
  final Widget boton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                BarraCerrar(progreso: progreso),
                // Los campos se desplazan; el botón queda fijo abajo.
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: hijos),
                  ),
                ),
                Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), child: boton),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BroteHabla extends StatelessWidget {
  const _BroteHabla(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BroteAvatar(tamano: 72),
        const SizedBox(width: 12),
        Flexible(
          child: TarjetaSenda(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(texto, style: SendaTexto.titulo(context, size: 17)),
          ),
        ),
      ],
    );
  }
}

/// Pantalla 2 del prototipo: registro.
class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _mayor = false;
  bool _representante = false;
  bool _datos = false;
  bool _ocultar = true;
  bool _creando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  List<bool> get _pasos => [
    _nombre.text.trim().isNotEmpty,
    _correoValido.hasMatch(_correo.text.trim()),
    _clave.text.length >= 8,
    _mayor || _representante,
    _datos,
  ];

  Future<void> _crear() async {
    setState(() => _creando = true);
    final almacen = Senda.de(context).datos;
    final navegador = Navigator.of(context);
    await almacen.crearCuenta(
      nombre: _nombre.text,
      correo: _correo.text,
      contrasena: _clave.text,
      mayorDeEdad: _mayor,
      autorizaRepresentante: !_mayor && _representante,
    );
    navegador.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final pasos = _pasos;
    final completos = pasos.where((p) => p).length;
    final nombre = _nombre.text.trim();
    void refrescar(_) => setState(() {});
    return _Formulario(
      progreso: completos / pasos.length,
      boton: BotonSenda(context.t.appCrearCuenta, alTocar: completos == pasos.length && !_creando ? _crear : null),
      hijos: [
        _BroteHabla(nombre.isEmpty ? context.t.appComoTeLlamas : context.t.appMuchoGusto(nombre)),
        const SizedBox(height: 18),
        TextField(
          controller: _nombre,
          onChanged: refrescar,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          decoration: _campo(context, context.t.appCampoNombre),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _correo,
          onChanged: refrescar,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: _campo(
            context,
            context.t.appCampoCorreo,
            error: _correo.text.contains('@') && !pasos[1] ? context.t.appCorreoInvalido : null,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _clave,
          onChanged: refrescar,
          obscureText: _ocultar,
          autocorrect: false,
          enableSuggestions: false,
          decoration: _campo(
            context,
            context.t.appCampoContrasena,
            error: _clave.text.isNotEmpty && !pasos[2] ? context.t.appContrasenaCorta : null,
            icono: IconButton(
              tooltip: context.t.appMostrarContrasena,
              icon: Icon(_ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _ocultar = !_ocultar),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _Casilla(
          valor: _mayor,
          titulo: context.t.appMayorTitulo,
          detalle: context.t.appMayorDetalle,
          alCambiar: (v) => setState(() => _mayor = v),
        ),
        if (!_mayor) ...[
          const SizedBox(height: 14),
          _Casilla(
            valor: _representante,
            titulo: context.t.appRepresentanteTitulo,
            detalle: context.t.appRepresentanteDetalle,
            alCambiar: (v) => setState(() => _representante = v),
          ),
        ],
        const SizedBox(height: 14),
        _Casilla(
          valor: _datos,
          titulo: context.t.appDatosTitulo,
          detalle: context.t.appDatosDetalle,
          alCambiar: (v) => setState(() => _datos = v),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.acentos.fondo(Acento.celeste),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, color: context.acentos.texto(Acento.celeste)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.t.appPrivacidad,
                  style: SendaTexto.cuerpo(size: 13, peso: 700, color: context.acentos.texto(Acento.celeste)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({required this.valor, required this.titulo, required this.detalle, required this.alCambiar});

  final bool valor;
  final String titulo;
  final String detalle;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colores.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: valor ? context.colores.primary : context.colores.outlineVariant, width: 2),
      ),
      child: CheckboxListTile(
        value: valor,
        onChanged: (v) => alCambiar(v ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
        title: Text(titulo, style: SendaTexto.cuerpo(size: 16, peso: 800)),
        subtitle: Text(detalle, style: SendaTexto.cuerpo(size: 13, color: context.colores.onSurfaceVariant)),
      ),
    );
  }
}

/// «Ya tengo una cuenta»: la cuenta creada en este teléfono.
class Entrar extends StatefulWidget {
  const Entrar({super.key});

  @override
  State<Entrar> createState() => _EntrarState();
}

class _EntrarState extends State<Entrar> {
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final almacen = Senda.de(context).datos;
    final navegador = Navigator.of(context);
    final t = context.t;
    if (!almacen.hayCuenta) {
      setState(() => _error = t.appSinCuenta);
      return;
    }
    if (await almacen.entrar(_correo.text, _clave.text)) {
      navegador.popUntil((r) => r.isFirst);
    } else if (mounted) {
      setState(() => _error = t.appEntrarError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Formulario(
      progreso: 0,
      boton: BotonSenda(context.t.appEntrar, alTocar: _entrar),
      hijos: [
        _BroteHabla(context.t.appEntrarTitulo),
        const SizedBox(height: 18),
        TextField(
          controller: _correo,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: _campo(context, context.t.appCampoCorreo),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _clave,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: (_) => _entrar(),
          decoration: _campo(context, context.t.appCampoContrasena),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, style: SendaTexto.cuerpo(size: 14, peso: 800, color: context.colores.error)),
        ],
      ],
    );
  }
}
