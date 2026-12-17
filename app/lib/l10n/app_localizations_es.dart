// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitulo => 'Senda';

  @override
  String get marca => 'SENDA';

  @override
  String get volver => 'Volver';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get consultar => 'Consultar';

  @override
  String semestres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semestres',
      one: '1 semestre',
    );
    return '$_temp0';
  }

  @override
  String semestresRotulo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semestres',
      one: 'semestre',
    );
    return '$_temp0';
  }

  @override
  String revisaInternet(String error) {
    return '$error. Revisa tu internet y vuelve a intentarlo.';
  }

  @override
  String get noPuedoConectarme => 'Ahora no puedo conectarme';

  @override
  String get modoDemoTooltip => 'Modo de demostración';

  @override
  String get modoDemoTitulo => 'Modo de demostración de la API';

  @override
  String get modoNormal => 'Con datos';

  @override
  String get modoLento => 'Carga lenta (4 s)';

  @override
  String get modoError => 'Error de conexión';

  @override
  String get modoVacio => 'Sin datos (vacío)';

  @override
  String get errorSinConexion => 'Sin conexión';

  @override
  String get errorTiempo => 'La conexión tardó demasiado';

  @override
  String get errorFormato => 'La respuesta del servidor no se entendió';

  @override
  String errorServidor(int codigo) {
    return 'El servidor respondió con el código $codigo';
  }

  @override
  String get errorNoEncontrado => 'No encontrado';

  @override
  String get navInicio => 'Inicio';

  @override
  String get portadaLema =>
      'Encuentra tu camino. Brote te acompaña en cada paso.';

  @override
  String get portadaSubtitulo =>
      'Proyecto integrador · Fase I · dos pantallas por integrante';

  @override
  String get portadaNota =>
      'Datos de ejemplo servidos por una API simulada. Usa el ícono del frasco en cada pantalla para ver los estados de carga, error y vacío.';

  @override
  String misDosPantallas(String nombre) {
    return '$nombre: mis 2 pantallas';
  }

  @override
  String menuTitulo(String nombre) {
    return '$nombre · mis 2 pantallas';
  }

  @override
  String pantallaNDe2(int numero) {
    return 'PANTALLA $numero DE 2';
  }

  @override
  String get menuNota =>
      'En cada pantalla, el ícono del frasco cambia el modo de la API: con datos, carga lenta, error de conexión y sin datos. Así grabas los cuatro estados.';

  @override
  String get rolMaria => 'Líder de la app';

  @override
  String get rolAurora => 'Líder de IA y datos';

  @override
  String get rolSteven => 'Líder de backend y seguridad';

  @override
  String get misCarrerasTitulo => 'Mis carreras';

  @override
  String get misCarrerasDetalle => 'Radar RIASEC y top 3 con afinidad';

  @override
  String get fichaTitulo => 'Ficha de carrera';

  @override
  String get fichaDetalle => 'Por qué para ti, qué se estudia y dónde';

  @override
  String get sesionTutorTitulo => 'Sesión con el tutor';

  @override
  String get sesionTutorDetalle => 'Chat con Brote';

  @override
  String get miniRetosTitulo => 'Mini retos';

  @override
  String get miniRetosDetalle => 'Situaciones de un día de trabajo';

  @override
  String get dondeEstudiarTitulo => '¿Dónde estudiar?';

  @override
  String get dondeEstudiarDetalle =>
      'Instituciones con filtros, costo y distancia';

  @override
  String get detalleTitulo => 'Detalle de institución';

  @override
  String get detalleDetalle => 'Costo total y viaje en bus';

  @override
  String get riasecR => 'Realista';

  @override
  String get riasecI => 'Investigador';

  @override
  String get riasecA => 'Artístico';

  @override
  String get riasecS => 'Social';

  @override
  String get riasecE => 'Emprendedor';

  @override
  String get riasecC => 'Convencional';

  @override
  String get adjetivoR => 'realista';

  @override
  String get adjetivoI => 'investigador';

  @override
  String get adjetivoA => 'artístico';

  @override
  String get adjetivoS => 'social';

  @override
  String get adjetivoE => 'emprendedor';

  @override
  String get adjetivoC => 'convencional';

  @override
  String get misCarrerasEncabezado => 'Carreras que van contigo';

  @override
  String get misCarrerasSubtitulo => 'Pantalla 1 de María · Mis carreras';

  @override
  String get preliminar => 'Preliminar';

  @override
  String get misCarrerasCargando => 'Brote está buscando tus carreras…';

  @override
  String get misCarrerasError => 'No pude cargar tus carreras';

  @override
  String get misCarrerasVacioTitulo => 'Completa tu primera sesión';

  @override
  String get misCarrerasVacioDetalle =>
      'Cuando termines una sesión con Brote, aquí verás tu perfil y tus primeras carreras.';

  @override
  String get tuTop3 => 'Tu top 3';

  @override
  String get misCarrerasAviso =>
      'Senda orienta, no decide: la elección final es tuya. Los datos de esta pantalla son un ejemplo del prototipo.';

  @override
  String get eresMas => 'Eres más ';

  @override
  String sesionesDeTotal(int completadas, int total) {
    return '$completadas de $total sesiones';
  }

  @override
  String get perfilSeCompleta =>
      'Tu perfil RIASEC se completa con cada sesión.';

  @override
  String get fichaSubtitulo => 'Pantalla 2 de María · Ficha de carrera';

  @override
  String get fichaCargando => 'Brote está abriendo la ficha…';

  @override
  String get fichaError => 'No pude abrir la ficha';

  @override
  String get fichaVacioTitulo => 'Esta ficha todavía no está disponible';

  @override
  String get fichaVacioDetalle =>
      'Estamos preparando la información de esta carrera. Mientras tanto, mira las otras del top 3.';

  @override
  String get fichaEtiqueta => 'FICHA DE CARRERA';

  @override
  String get afinidad => 'afinidad';

  @override
  String get perfilIdeal => 'perfil ideal';

  @override
  String get porDefinir => 'Por definir';

  @override
  String get broteDicePorQue => 'Brote dice: por qué para ti';

  @override
  String get queSeEstudia => 'Qué se estudia';

  @override
  String get dondeSeEstudiaLoja => 'Dónde se estudia en Loja';

  @override
  String get fichaAviso =>
      'Senda orienta, no decide. Datos de ejemplo del prototipo; confirma la oferta en cada institución.';

  @override
  String get sesionTutorEncabezado => 'Sesión con Brote';

  @override
  String get sesionTutorSubtitulo =>
      'Pantalla 1 de Aurora · Sesión con el tutor';

  @override
  String sesionNDeTotal(int sesion, int total) {
    return 'SESIÓN $sesion DE $total';
  }

  @override
  String respuestasSesion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Llevas $count respuestas en esta sesión',
      one: 'Llevas 1 respuesta en esta sesión',
      zero: 'Todavía no has respondido en esta sesión',
    );
    return '$_temp0';
  }

  @override
  String get progresoSesion => 'Progreso de la sesión';

  @override
  String get avisoIA => 'Brote es una IA. A la IA solo llega texto anónimo.';

  @override
  String get estoyListo => '¡Estoy listo!';

  @override
  String get escribeRespuesta => 'Escribe tu respuesta…';

  @override
  String get enviar => 'Enviar';

  @override
  String get broteEscribiendo => 'Brote está escribiendo…';

  @override
  String chatError(String error) {
    return 'Ahora no puedo conectarme ($error). Tu mensaje no se perdió.';
  }

  @override
  String get miniRetosSubtitulo =>
      'Pantalla 2 de Aurora · Mini retos de profesiones';

  @override
  String get retosCargando => 'Brote está preparando tus retos…';

  @override
  String get retosEnviando => 'Brote está sumando tus respuestas…';

  @override
  String retosErrorEnviar(String error) {
    return '$error. Tus respuestas no se perdieron; reintenta para enviarlas.';
  }

  @override
  String get retosVacioTitulo => 'Hoy no hay retos nuevos';

  @override
  String get retosVacioDetalle =>
      'Vuelve mañana: Brote te prepara situaciones nuevas cada día.';

  @override
  String retoNDeTotal(int numero, int total) {
    return 'RETO $numero DE $total';
  }

  @override
  String get hoyElegisteMas => 'Hoy elegiste más como ';

  @override
  String get repetirRetos => 'Repetir los retos';

  @override
  String get dondeEstudiarSubtitulo => 'Pantalla 1 de Steven · desde Catacocha';

  @override
  String quedoEnOpciones(String institucion) {
    return '$institucion quedó en tus opciones';
  }

  @override
  String salioDeOpciones(String institucion) {
    return '$institucion salió de tus opciones';
  }

  @override
  String get errorOfertas =>
      'No pudimos traer las ofertas. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get sinOfertasTitulo => 'No hay ofertas con ese presupuesto';

  @override
  String get sinOfertasDetalle =>
      'Sube el presupuesto o quita algún filtro para ver más opciones.';

  @override
  String get quitarFiltros => 'Quitar filtros';

  @override
  String nOpciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opciones',
      one: '1 opción',
      zero: 'Ninguna opción',
    );
    return '$_temp0';
  }

  @override
  String avisoColegiatura(String fecha) {
    return 'Solo colegiatura: no incluye transporte, vivienda ni materiales. Datos consultados en $fecha; confírmalos en cada institución.';
  }

  @override
  String get detalleSubtitulo => 'Pantalla 2 de Steven · costo total y bus';

  @override
  String noSePudoGuardar(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get errorDetalle =>
      'No pudimos traer el detalle. Revisa tu internet y vuelve a intentarlo.';

  @override
  String get ofertaNoDisponibleTitulo => 'Esta oferta ya no está disponible';

  @override
  String get ofertaNoDisponibleDetalle =>
      'Puede que la institución la haya retirado. Vuelve a la lista y elige otra opción.';

  @override
  String get guardando => 'Guardando…';

  @override
  String get enMisOpcionesQuitar => 'En mis opciones · quitar';

  @override
  String get guardarEnOpciones => 'Guardar en mis opciones';

  @override
  String get enMisOpciones => 'En mis opciones';

  @override
  String busPorTrayecto(String min, String max) {
    return 'USD $min a $max por trayecto';
  }

  @override
  String get sinViaje => 'Sin viaje';

  @override
  String get sinViajeMinuscula => 'sin viaje';

  @override
  String get distanciaConsultar => 'distancia: consultar';

  @override
  String enBus(String duracion) {
    return '$duracion en bus';
  }

  @override
  String get modalidadConsultar => 'Modalidad: consultar';

  @override
  String get semestresConsultar => 'Semestres: consultar';

  @override
  String descuentoPaltas(int porcentaje) {
    return '$porcentaje % desc. Paltas';
  }

  @override
  String get cuantoCuesta => 'Cuánto cuesta';

  @override
  String get porSemestre => 'Por semestre';

  @override
  String get carreraCompleta => 'Carrera completa (estimado)';

  @override
  String get soloColegiatura =>
      'Solo colegiatura (costo × semestres): no incluye transporte, vivienda ni materiales.';

  @override
  String get comoLlegar => 'Cómo llegar desde Catacocha';

  @override
  String get ciudad => 'Ciudad';

  @override
  String get distancia => 'Distancia';

  @override
  String get enCatacocha => 'En Catacocha';

  @override
  String get tiempoBus => 'Tiempo en bus';

  @override
  String get costoBus => 'Costo del bus';

  @override
  String fuenteConsultado(String fuente, String fecha) {
    return 'Fuente: $fuente · consultado en $fecha. Confirma costos y cupos en la institución.';
  }

  @override
  String get tipoPublica => 'Pública';

  @override
  String get tipoParticular => 'Particular';

  @override
  String get tipoInstituto => 'Instituto';

  @override
  String get modalidadPresencial => 'Presencial';

  @override
  String get modalidadEnLinea => 'En línea';

  @override
  String get modalidadMixta => 'Presencial y en línea';

  @override
  String get carrera => 'Carrera';

  @override
  String get todasCarreras => 'Todas las carreras';

  @override
  String get tipoInstitucion => 'Tipo de institución';

  @override
  String get modalidad => 'Modalidad';

  @override
  String get presupuestoSemestre => 'Presupuesto por semestre';

  @override
  String get sinLimite => 'Sin límite';

  @override
  String hastaMonto(String monto) {
    return 'Hasta $monto';
  }

  @override
  String get idiomaTooltip => 'Cambiar idioma';

  @override
  String get idiomaTelefono => 'Idioma del teléfono';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'English';

  @override
  String get muestraTooltip => 'Muestra tipográfica';

  @override
  String get muestraTitulo => 'Muestra tipográfica';

  @override
  String get muestraSubtitulo => 'La fuente del cliente, empaquetada en la app';

  @override
  String get muestraTitulos => 'Títulos · Fredoka';

  @override
  String get muestraCuerpo => 'Texto · Nunito Sans';

  @override
  String muestraPeso(String familia, int peso) {
    return '$familia · peso $peso';
  }

  @override
  String get muestraFrase =>
      '¿Qué carrera va contigo? Brote te acompaña: ñandú, pingüino, acción.';

  @override
  String get muestraNota =>
      'Cada peso es un archivo propio, declarado con su weight en pubspec.yaml: la negrita es real, no simulada. La familia sale del tema (fontFamily en ThemeData).';

  @override
  String carrerasFavoritas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carreras favoritas',
      one: '1 carrera favorita',
      zero: 'Aún no marcas carreras favoritas',
    );
    return '$_temp0';
  }

  @override
  String marcarFavorita(String carrera) {
    return 'Marcar $carrera como favorita';
  }

  @override
  String quitarFavorita(String carrera) {
    return 'Quitar $carrera de favoritas';
  }

  @override
  String get appEmpezar => '¡Empezar mi senda!';

  @override
  String get appYaTengoCuenta => 'Ya tengo una cuenta';

  @override
  String get appTocaBrote => 'Toca a Brote para saludar';

  @override
  String get appSaludoBrote => '¡Hola! Qué bueno verte.';

  @override
  String get appCerrar => 'Cerrar';

  @override
  String get appComoTeLlamas => '¡Hola! ¿Cómo te llamas?';

  @override
  String appMuchoGusto(String nombre) {
    return '¡Mucho gusto, $nombre!';
  }

  @override
  String get appCampoNombre => '¿Cómo te llamo?';

  @override
  String get appCampoCorreo => 'Correo electrónico';

  @override
  String get appCampoContrasena => 'Contraseña (mín. 8 caracteres)';

  @override
  String get appMostrarContrasena => 'Mostrar u ocultar la contraseña';

  @override
  String get appMayorTitulo => 'Tengo 18 años o más';

  @override
  String get appMayorDetalle =>
      'Si eres menor, tu representante debe autorizar.';

  @override
  String get appRepresentanteTitulo => 'Mi representante autoriza';

  @override
  String get appRepresentanteDetalle =>
      'Para marcar en persona: soy su padre, madre o representante y autorizo el uso de Senda.';

  @override
  String get appDatosTitulo => 'Acepto el uso de mis datos';

  @override
  String get appDatosDetalle =>
      'Mis respuestas arman mi perfil. El DECE solo las ve si doy permiso.';

  @override
  String get appPrivacidad =>
      'Tus respuestas se guardan solo en este teléfono. Puedes borrar tus datos cuando quieras.';

  @override
  String get appCrearCuenta => 'Crear cuenta';

  @override
  String get appCorreoInvalido => 'Escribe un correo válido';

  @override
  String get appContrasenaCorta => 'Mínimo 8 caracteres';

  @override
  String get appEntrarTitulo => '¡Qué bueno que volviste!';

  @override
  String get appEntrar => 'Entrar';

  @override
  String get appEntrarError => 'El correo o la contraseña no coinciden.';

  @override
  String get appSinCuenta => 'En este teléfono todavía no hay una cuenta.';

  @override
  String get appTabSenda => 'Senda';

  @override
  String get appTabBrote => 'Brote';

  @override
  String get appTabPerfil => 'Perfil';

  @override
  String get appTabCarreras => 'Carreras';

  @override
  String appRacha(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Racha de $n días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String appPuntos(int n) {
    return '$n puntos';
  }

  @override
  String get appApoyo => 'Apoyo y ayuda';

  @override
  String appHola(String nombre) {
    return '¡Hola, $nombre!';
  }

  @override
  String appHoyToca(String tema) {
    return 'Hoy toca: $tema. ¿Vamos?';
  }

  @override
  String get appSendaCompleta =>
      'Completaste las cinco sesiones. Mira tu perfil y tus carreras.';

  @override
  String appBroteCrece(int n, int total) {
    return 'Brote crece con cada sesión · $n de $total';
  }

  @override
  String get appRetoRapido => 'RETO RÁPIDO';

  @override
  String appXp(int n) {
    return '+$n XP';
  }

  @override
  String get appRetosListos => 'Respondiste todos los mini retos. ¡Bien hecho!';

  @override
  String get appTuSenda => 'Tu senda';

  @override
  String appNDeTotal(int n, int total) {
    return '$n de $total';
  }

  @override
  String get appSesionBloqueada =>
      'Termina la sesión anterior para abrir esta.';

  @override
  String get appEstadoTerminada => 'Terminada';

  @override
  String get appEstadoActual => 'En curso';

  @override
  String get appEstadoPendiente => 'Pendiente';

  @override
  String get appModoGuiado => 'Modo guiado sin IA · elige una opción';

  @override
  String appIntroGuiado(String saludo) {
    return '$saludo Elige la opción que más se parezca a ti.';
  }

  @override
  String get appContarAlgo => 'Quiero contarle algo a Brote';

  @override
  String get appAnotado =>
      'Gracias por contármelo, lo anoté. Para armar tu perfil, elige la opción que más se parezca a ti.';

  @override
  String get appMensajeApoyo =>
      'Gracias por confiar en mí. Lo que sientes importa y no tienes que cargarlo a solas. Habla hoy con el DECE de tu colegio o con un adulto de confianza. Si estás en peligro, llama al 911.';

  @override
  String get appSesionTerminada =>
      '¡Sesión terminada! Tu perfil ya se actualizó.';

  @override
  String get appVerPerfil => 'Ver mi perfil';

  @override
  String get appVolverSenda => 'Volver a mi senda';

  @override
  String get appRepetirSesion => 'Cambiar mis respuestas';

  @override
  String appTambienTienes(String a, String b) {
    return 'También tienes mucho de $a y $b. Se completa con cada sesión.';
  }

  @override
  String get appTop => 'Top';

  @override
  String get appPerfilVacioTitulo => 'Tu radar está por crecer';

  @override
  String get appPerfilVacioDetalle =>
      'Responde tu primera sesión con Brote y aquí verás tu perfil.';

  @override
  String get appEmpezarSesion => 'Ir a mi sesión';

  @override
  String get appCarrerasTitulo => 'Carreras que van contigo';

  @override
  String get appCarrerasVacioTitulo => 'Todavía no hay recomendaciones';

  @override
  String get appCarrerasVacioDetalle =>
      'Termina tu primera sesión y Brote te propondrá tres carreras.';

  @override
  String appPuestoSemestres(int puesto, String semestres) {
    return '#$puesto · $semestres';
  }

  @override
  String get appDuracionConsultar => 'duración por consultar';

  @override
  String appPorQue(String a, String b) {
    return 'Tu lado $a y $b encaja con esta carrera.';
  }

  @override
  String appElegiste(int n, String opcion) {
    return 'En la sesión $n elegiste «$opcion».';
  }

  @override
  String get appFueraDeAlcance =>
      'Ojo: ninguna opción registrada encaja con tu presupuesto o modalidad.';

  @override
  String get appVerDondeEstudiar => '¿Dónde estudiar?';

  @override
  String get appAvisoOrientacion =>
      'Senda orienta, no decide. Los perfiles de las carreras son provisionales.';

  @override
  String get appMisCarreras => 'Mis carreras';

  @override
  String appFichaPuesto(int puesto) {
    return 'FICHA DE CARRERA · #$puesto';
  }

  @override
  String get appMiCuenta => 'Mi cuenta y privacidad';

  @override
  String appCodigo(String codigo) {
    return 'Tu código: $codigo';
  }

  @override
  String get appIdioma => 'Idioma';

  @override
  String get appCopiarResumen => 'Copiar mi resumen para el DECE';

  @override
  String get appResumenCopiado =>
      'Resumen copiado. Pégalo donde quieras compartirlo.';

  @override
  String appResumenTitulo(String codigo) {
    return 'Resumen de Senda · $codigo';
  }

  @override
  String appResumenSesiones(int n) {
    return 'Sesiones terminadas: $n de 5';
  }

  @override
  String get appCerrarSesion => 'Cerrar sesión';

  @override
  String get appBorrarDatos => 'Borrar mis datos';

  @override
  String get appBorrarPregunta =>
      '¿Borrar tu cuenta y todas tus respuestas de este teléfono? No se puede deshacer.';

  @override
  String get appCancelar => 'Cancelar';

  @override
  String get appBorrar => 'Borrar';

  @override
  String get appApoyoTitulo => '¿Necesitas hablar con alguien?';

  @override
  String get appApoyoDece =>
      'Acércate al DECE de tu colegio: su trabajo es escucharte y orientarte, con confidencialidad.';

  @override
  String get appApoyoEmergencia =>
      'Si estás en peligro o piensas en hacerte daño, llama al 911 ahora.';

  @override
  String get appApoyoLimite =>
      'Senda no es un servicio de salud y no detecta todas las situaciones.';

  @override
  String get appEntendido => 'Entendido';

  @override
  String appPorQueUno(String a) {
    return 'Tu lado $a encaja con esta carrera.';
  }

  @override
  String get appPorQueCerca =>
      'Por ahora es de las más cercanas a tus respuestas.';

  @override
  String get appDesdeCatacocha => 'Desde Catacocha';
}
