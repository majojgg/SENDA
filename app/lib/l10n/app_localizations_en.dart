// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitulo => 'Senda';

  @override
  String get marca => 'SENDA';

  @override
  String get volver => 'Back';

  @override
  String get reintentar => 'Retry';

  @override
  String get consultar => 'Ask';

  @override
  String semestres(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semesters',
      one: '1 semester',
    );
    return '$_temp0';
  }

  @override
  String semestresRotulo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semesters',
      one: 'semester',
    );
    return '$_temp0';
  }

  @override
  String revisaInternet(String error) {
    return '$error. Check your internet connection and try again.';
  }

  @override
  String get noPuedoConectarme => 'I can\'t connect right now';

  @override
  String get modoDemoTooltip => 'Demo mode';

  @override
  String get modoDemoTitulo => 'API demo mode';

  @override
  String get modoNormal => 'With data';

  @override
  String get modoLento => 'Slow loading (4 s)';

  @override
  String get modoError => 'Connection error';

  @override
  String get modoVacio => 'No data (empty)';

  @override
  String get errorSinConexion => 'No connection';

  @override
  String get errorTiempo => 'The connection took too long';

  @override
  String get errorFormato => 'The server response could not be read';

  @override
  String errorServidor(int codigo) {
    return 'The server responded with code $codigo';
  }

  @override
  String get errorNoEncontrado => 'Not found';

  @override
  String get navInicio => 'Home';

  @override
  String get portadaLema =>
      'Find your path. Brote is with you every step of the way.';

  @override
  String get portadaSubtitulo =>
      'Capstone project · Phase I · two screens per team member';

  @override
  String get portadaNota =>
      'Sample data served by a simulated API. Use the flask icon on each screen to see the loading, error and empty states.';

  @override
  String misDosPantallas(String nombre) {
    return '$nombre: my 2 screens';
  }

  @override
  String menuTitulo(String nombre) {
    return '$nombre · my 2 screens';
  }

  @override
  String pantallaNDe2(int numero) {
    return 'SCREEN $numero OF 2';
  }

  @override
  String get menuNota =>
      'On each screen, the flask icon switches the API mode: with data, slow loading, connection error and no data. That way you can record all four states.';

  @override
  String get rolMaria => 'App lead';

  @override
  String get rolAurora => 'AI and data lead';

  @override
  String get rolSteven => 'Backend and security lead';

  @override
  String get misCarrerasTitulo => 'My careers';

  @override
  String get misCarrerasDetalle => 'RIASEC radar and top 3 by affinity';

  @override
  String get fichaTitulo => 'Career profile';

  @override
  String get fichaDetalle => 'Why it suits you, what you study and where';

  @override
  String get sesionTutorTitulo => 'Session with the tutor';

  @override
  String get sesionTutorDetalle => 'Chat with Brote';

  @override
  String get miniRetosTitulo => 'Mini challenges';

  @override
  String get miniRetosDetalle => 'Situations from a working day';

  @override
  String get dondeEstudiarTitulo => 'Where to study?';

  @override
  String get dondeEstudiarDetalle =>
      'Institutions with filters, cost and distance';

  @override
  String get detalleTitulo => 'Institution details';

  @override
  String get detalleDetalle => 'Total cost and bus trip';

  @override
  String get riasecR => 'Realistic';

  @override
  String get riasecI => 'Investigative';

  @override
  String get riasecA => 'Artistic';

  @override
  String get riasecS => 'Social';

  @override
  String get riasecE => 'Enterprising';

  @override
  String get riasecC => 'Conventional';

  @override
  String get adjetivoR => 'realistic';

  @override
  String get adjetivoI => 'investigative';

  @override
  String get adjetivoA => 'artistic';

  @override
  String get adjetivoS => 'social';

  @override
  String get adjetivoE => 'enterprising';

  @override
  String get adjetivoC => 'conventional';

  @override
  String get misCarrerasEncabezado => 'Careers that suit you';

  @override
  String get misCarrerasSubtitulo => 'María\'s screen 1 · My careers';

  @override
  String get preliminar => 'Preliminary';

  @override
  String get misCarrerasCargando => 'Brote is looking for your careers…';

  @override
  String get misCarrerasError => 'I couldn\'t load your careers';

  @override
  String get misCarrerasVacioTitulo => 'Complete your first session';

  @override
  String get misCarrerasVacioDetalle =>
      'When you finish a session with Brote, you will see your profile and your first careers here.';

  @override
  String get tuTop3 => 'Your top 3';

  @override
  String get misCarrerasAviso =>
      'Senda guides, it doesn\'t decide: the final choice is yours. The data on this screen is a prototype example.';

  @override
  String get eresMas => 'You are more ';

  @override
  String sesionesDeTotal(int completadas, int total) {
    return '$completadas of $total sessions';
  }

  @override
  String get perfilSeCompleta =>
      'Your RIASEC profile fills in with every session.';

  @override
  String get fichaSubtitulo => 'María\'s screen 2 · Career profile';

  @override
  String get fichaCargando => 'Brote is opening the profile…';

  @override
  String get fichaError => 'I couldn\'t open the profile';

  @override
  String get fichaVacioTitulo => 'This profile is not available yet';

  @override
  String get fichaVacioDetalle =>
      'We are preparing the information for this career. In the meantime, look at the others in your top 3.';

  @override
  String get fichaEtiqueta => 'CAREER PROFILE';

  @override
  String get afinidad => 'affinity';

  @override
  String get perfilIdeal => 'ideal profile';

  @override
  String get porDefinir => 'To be defined';

  @override
  String get broteDicePorQue => 'Brote says: why it suits you';

  @override
  String get queSeEstudia => 'What you study';

  @override
  String get dondeSeEstudiaLoja => 'Where to study it in Loja';

  @override
  String get fichaAviso =>
      'Senda guides, it doesn\'t decide. Prototype sample data; confirm the offer with each institution.';

  @override
  String get sesionTutorEncabezado => 'Session with Brote';

  @override
  String get sesionTutorSubtitulo =>
      'Aurora\'s screen 1 · Session with the tutor';

  @override
  String sesionNDeTotal(int sesion, int total) {
    return 'SESSION $sesion OF $total';
  }

  @override
  String respuestasSesion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have given $count answers in this session',
      one: 'You have given 1 answer in this session',
      zero: 'You haven\'t answered yet in this session',
    );
    return '$_temp0';
  }

  @override
  String get progresoSesion => 'Session progress';

  @override
  String get avisoIA => 'Brote is an AI. Only anonymous text reaches the AI.';

  @override
  String get estoyListo => 'I\'m ready!';

  @override
  String get escribeRespuesta => 'Type your answer…';

  @override
  String get enviar => 'Send';

  @override
  String get broteEscribiendo => 'Brote is typing…';

  @override
  String chatError(String error) {
    return 'I can\'t connect right now ($error). Your message was not lost.';
  }

  @override
  String get miniRetosSubtitulo =>
      'Aurora\'s screen 2 · Career mini challenges';

  @override
  String get retosCargando => 'Brote is preparing your challenges…';

  @override
  String get retosEnviando => 'Brote is adding up your answers…';

  @override
  String retosErrorEnviar(String error) {
    return '$error. Your answers were not lost; retry to send them.';
  }

  @override
  String get retosVacioTitulo => 'No new challenges today';

  @override
  String get retosVacioDetalle =>
      'Come back tomorrow: Brote prepares new situations every day.';

  @override
  String retoNDeTotal(int numero, int total) {
    return 'CHALLENGE $numero OF $total';
  }

  @override
  String get hoyElegisteMas => 'Today your choices were mostly ';

  @override
  String get repetirRetos => 'Repeat the challenges';

  @override
  String get dondeEstudiarSubtitulo => 'Steven\'s screen 1 · from Catacocha';

  @override
  String quedoEnOpciones(String institucion) {
    return '$institucion was added to your options';
  }

  @override
  String salioDeOpciones(String institucion) {
    return '$institucion was removed from your options';
  }

  @override
  String get errorOfertas =>
      'We couldn\'t load the offers. Check your internet connection and try again.';

  @override
  String get sinOfertasTitulo => 'No offers within that budget';

  @override
  String get sinOfertasDetalle =>
      'Raise the budget or remove a filter to see more options.';

  @override
  String get quitarFiltros => 'Clear filters';

  @override
  String nOpciones(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count options',
      one: '1 option',
      zero: 'No options',
    );
    return '$_temp0';
  }

  @override
  String avisoColegiatura(String fecha) {
    return 'Tuition only: transport, housing and materials are not included. Data checked in $fecha; confirm it with each institution.';
  }

  @override
  String get detalleSubtitulo => 'Steven\'s screen 2 · total cost and bus';

  @override
  String noSePudoGuardar(String error) {
    return 'Could not save: $error';
  }

  @override
  String get errorDetalle =>
      'We couldn\'t load the details. Check your internet connection and try again.';

  @override
  String get ofertaNoDisponibleTitulo => 'This offer is no longer available';

  @override
  String get ofertaNoDisponibleDetalle =>
      'The institution may have withdrawn it. Go back to the list and choose another option.';

  @override
  String get guardando => 'Saving…';

  @override
  String get enMisOpcionesQuitar => 'In my options · remove';

  @override
  String get guardarEnOpciones => 'Save to my options';

  @override
  String get enMisOpciones => 'In my options';

  @override
  String busPorTrayecto(String min, String max) {
    return 'USD $min to $max per trip';
  }

  @override
  String get sinViaje => 'No travel';

  @override
  String get sinViajeMinuscula => 'no travel';

  @override
  String get distanciaConsultar => 'distance: ask';

  @override
  String enBus(String duracion) {
    return '$duracion by bus';
  }

  @override
  String get modalidadConsultar => 'Mode of study: ask';

  @override
  String get semestresConsultar => 'Semesters: ask';

  @override
  String descuentoPaltas(int porcentaje) {
    return '$porcentaje% off for Paltas';
  }

  @override
  String get cuantoCuesta => 'How much it costs';

  @override
  String get porSemestre => 'Per semester';

  @override
  String get carreraCompleta => 'Full program (estimate)';

  @override
  String get soloColegiatura =>
      'Tuition only (cost × semesters): transport, housing and materials are not included.';

  @override
  String get comoLlegar => 'How to get there from Catacocha';

  @override
  String get ciudad => 'City';

  @override
  String get distancia => 'Distance';

  @override
  String get enCatacocha => 'In Catacocha';

  @override
  String get tiempoBus => 'Bus time';

  @override
  String get costoBus => 'Bus fare';

  @override
  String fuenteConsultado(String fuente, String fecha) {
    return 'Source: $fuente · checked in $fecha. Confirm costs and places with the institution.';
  }

  @override
  String get tipoPublica => 'Public';

  @override
  String get tipoParticular => 'Private';

  @override
  String get tipoInstituto => 'Institute';

  @override
  String get modalidadPresencial => 'On campus';

  @override
  String get modalidadEnLinea => 'Online';

  @override
  String get modalidadMixta => 'On campus and online';

  @override
  String get carrera => 'Career';

  @override
  String get todasCarreras => 'All careers';

  @override
  String get tipoInstitucion => 'Type of institution';

  @override
  String get modalidad => 'Mode of study';

  @override
  String get presupuestoSemestre => 'Budget per semester';

  @override
  String get sinLimite => 'No limit';

  @override
  String hastaMonto(String monto) {
    return 'Up to $monto';
  }

  @override
  String get idiomaTooltip => 'Change language';

  @override
  String get idiomaTelefono => 'Phone language';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'English';

  @override
  String get muestraTooltip => 'Type specimen';

  @override
  String get muestraTitulo => 'Type specimen';

  @override
  String get muestraSubtitulo => 'The client\'s font, bundled with the app';

  @override
  String get muestraTitulos => 'Headings · Fredoka';

  @override
  String get muestraCuerpo => 'Body text · Nunito Sans';

  @override
  String muestraPeso(String familia, int peso) {
    return '$familia · weight $peso';
  }

  @override
  String get muestraFrase =>
      'Which degree suits you? Brote is with you: jaguar, quiz, café.';

  @override
  String get muestraNota =>
      'Each weight is its own file, declared with its weight in pubspec.yaml: bold is real, not synthesized. The family comes from the theme (fontFamily in ThemeData).';

  @override
  String carrerasFavoritas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorite careers',
      one: '1 favorite career',
      zero: 'No favorite careers yet',
    );
    return '$_temp0';
  }

  @override
  String marcarFavorita(String carrera) {
    return 'Add $carrera to favorites';
  }

  @override
  String quitarFavorita(String carrera) {
    return 'Remove $carrera from favorites';
  }

  @override
  String get appEmpezar => 'Start my path!';

  @override
  String get appYaTengoCuenta => 'I already have an account';

  @override
  String get appTocaBrote => 'Tap Brote to say hi';

  @override
  String get appSaludoBrote => 'Hi! Great to see you.';

  @override
  String get appCerrar => 'Close';

  @override
  String get appComoTeLlamas => 'Hi! What\'s your name?';

  @override
  String appMuchoGusto(String nombre) {
    return 'Nice to meet you, $nombre!';
  }

  @override
  String get appCampoNombre => 'What should I call you?';

  @override
  String get appCampoCorreo => 'Email';

  @override
  String get appCampoContrasena => 'Password (min. 8 characters)';

  @override
  String get appMostrarContrasena => 'Show or hide password';

  @override
  String get appMayorTitulo => 'I am 18 or older';

  @override
  String get appMayorDetalle =>
      'If you are under 18, a parent or guardian must authorise you.';

  @override
  String get appRepresentanteTitulo => 'My guardian authorises';

  @override
  String get appRepresentanteDetalle =>
      'To be ticked in person: I am their parent or guardian and I authorise them to use Senda.';

  @override
  String get appDatosTitulo => 'I accept how my data is used';

  @override
  String get appDatosDetalle =>
      'My answers build my profile. The school counselling team only sees them if I allow it.';

  @override
  String get appPrivacidad =>
      'Your answers are stored only on this phone. You can delete your data whenever you like.';

  @override
  String get appCrearCuenta => 'Create account';

  @override
  String get appCorreoInvalido => 'Enter a valid email';

  @override
  String get appContrasenaCorta => 'At least 8 characters';

  @override
  String get appEntrarTitulo => 'Great to have you back!';

  @override
  String get appEntrar => 'Sign in';

  @override
  String get appEntrarError => 'Email or password do not match.';

  @override
  String get appSinCuenta => 'There is no account on this phone yet.';

  @override
  String get appTabSenda => 'Path';

  @override
  String get appTabBrote => 'Brote';

  @override
  String get appTabPerfil => 'Profile';

  @override
  String get appTabCarreras => 'Careers';

  @override
  String appRacha(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String appPuntos(int n) {
    return '$n points';
  }

  @override
  String get appApoyo => 'Support and help';

  @override
  String appHola(String nombre) {
    return 'Hi, $nombre!';
  }

  @override
  String appHoyToca(String tema) {
    return 'Today: $tema. Shall we?';
  }

  @override
  String get appSendaCompleta =>
      'You finished all five sessions. Check your profile and careers.';

  @override
  String appBroteCrece(int n, int total) {
    return 'Brote grows with each session · $n of $total';
  }

  @override
  String get appRetoRapido => 'QUICK CHALLENGE';

  @override
  String appXp(int n) {
    return '+$n XP';
  }

  @override
  String get appRetosListos => 'You answered every mini challenge. Well done!';

  @override
  String get appTuSenda => 'Your path';

  @override
  String appNDeTotal(int n, int total) {
    return '$n of $total';
  }

  @override
  String get appSesionBloqueada =>
      'Finish the previous session to unlock this one.';

  @override
  String get appEstadoTerminada => 'Completed';

  @override
  String get appEstadoActual => 'In progress';

  @override
  String get appEstadoPendiente => 'Locked';

  @override
  String get appModoGuiado => 'Guided mode without AI · choose an option';

  @override
  String appIntroGuiado(String saludo) {
    return '$saludo Choose the option that sounds most like you.';
  }

  @override
  String get appContarAlgo => 'I want to tell Brote something';

  @override
  String get appAnotado =>
      'Thanks for telling me, I noted it. To build your profile, choose the option that sounds most like you.';

  @override
  String get appMensajeApoyo =>
      'Thank you for trusting me. What you feel matters and you don\'t have to carry it alone. Talk today to your school counselling team or an adult you trust. If you are in danger, call 911.';

  @override
  String get appSesionTerminada =>
      'Session complete! Your profile is up to date.';

  @override
  String get appVerPerfil => 'See my profile';

  @override
  String get appVolverSenda => 'Back to my path';

  @override
  String get appRepetirSesion => 'Change my answers';

  @override
  String appTambienTienes(String a, String b) {
    return 'You also have a lot of $a and $b. It fills in with each session.';
  }

  @override
  String get appTop => 'Top';

  @override
  String get appPerfilVacioTitulo => 'Your radar is about to grow';

  @override
  String get appPerfilVacioDetalle =>
      'Answer your first session with Brote and your profile will appear here.';

  @override
  String get appEmpezarSesion => 'Go to my session';

  @override
  String get appCarrerasTitulo => 'Careers that fit you';

  @override
  String get appCarrerasVacioTitulo => 'No recommendations yet';

  @override
  String get appCarrerasVacioDetalle =>
      'Finish your first session and Brote will suggest three careers.';

  @override
  String appPuestoSemestres(int puesto, String semestres) {
    return '#$puesto · $semestres';
  }

  @override
  String get appDuracionConsultar => 'duration to be confirmed';

  @override
  String appPorQue(String a, String b) {
    return 'Your $a and $b side fits this career.';
  }

  @override
  String appElegiste(int n, String opcion) {
    return 'In session $n you chose “$opcion”.';
  }

  @override
  String get appFueraDeAlcance =>
      'Note: none of the listed options fits your budget or study mode.';

  @override
  String get appVerDondeEstudiar => 'Where to study?';

  @override
  String get appAvisoOrientacion =>
      'Senda guides, it does not decide. Career profiles are provisional.';

  @override
  String get appMisCarreras => 'My careers';

  @override
  String appFichaPuesto(int puesto) {
    return 'CAREER SHEET · #$puesto';
  }

  @override
  String get appMiCuenta => 'My account and privacy';

  @override
  String appCodigo(String codigo) {
    return 'Your code: $codigo';
  }

  @override
  String get appIdioma => 'Language';

  @override
  String get appCopiarResumen => 'Copy my summary for the counselling team';

  @override
  String get appResumenCopiado =>
      'Summary copied. Paste it wherever you want to share it.';

  @override
  String appResumenTitulo(String codigo) {
    return 'Senda summary · $codigo';
  }

  @override
  String appResumenSesiones(int n) {
    return 'Sessions completed: $n of 5';
  }

  @override
  String get appCerrarSesion => 'Sign out';

  @override
  String get appBorrarDatos => 'Delete my data';

  @override
  String get appBorrarPregunta =>
      'Delete your account and all your answers from this phone? This cannot be undone.';

  @override
  String get appCancelar => 'Cancel';

  @override
  String get appBorrar => 'Delete';

  @override
  String get appApoyoTitulo => 'Do you need to talk to someone?';

  @override
  String get appApoyoDece =>
      'Go to your school counselling team: their job is to listen and guide you, confidentially.';

  @override
  String get appApoyoEmergencia =>
      'If you are in danger or thinking of harming yourself, call 911 now.';

  @override
  String get appApoyoLimite =>
      'Senda is not a health service and does not detect every situation.';

  @override
  String get appEntendido => 'Got it';

  @override
  String appPorQueUno(String a) {
    return 'Your $a side fits this career.';
  }

  @override
  String get appPorQueCerca =>
      'For now it is among the closest to your answers.';

  @override
  String get appDesdeCatacocha => 'From Catacocha';
}
