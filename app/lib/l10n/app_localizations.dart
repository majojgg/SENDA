import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  /// Nombre de la app en el selector de tareas del teléfono (onGenerateTitle).
  ///
  /// In es, this message translates to:
  /// **'Senda'**
  String get appTitulo;

  /// Logotipo en texto de la portada, en mayúsculas. Es un nombre propio: no se traduce.
  ///
  /// In es, this message translates to:
  /// **'SENDA'**
  String get marca;

  /// Tooltip del botón atrás del encabezado de cada pantalla.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get volver;

  /// Botón para volver a pedir los datos después de un error.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// Se muestra cuando un dato (costo, duración) no está publicado y hay que consultarlo en la institución.
  ///
  /// In es, this message translates to:
  /// **'Consultar'**
  String get consultar;

  /// Duración de una carrera. Plural: 1 semestre / varios semestres.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 semestre} other{{count} semestres}}'**
  String semestres(int count);

  /// Rótulo bajo el número de semestres en la tarjeta de la ficha (el número va aparte).
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{semestre} other{semestres}}'**
  String semestresRotulo(int count);

  /// Detalle de un error de conexión. {error} es el motivo ya traducido (por ejemplo, «Sin conexión»).
  ///
  /// In es, this message translates to:
  /// **'{error}. Revisa tu internet y vuelve a intentarlo.'**
  String revisaInternet(String error);

  /// Título del mensaje de error cuando Brote no puede conectarse.
  ///
  /// In es, this message translates to:
  /// **'Ahora no puedo conectarme'**
  String get noPuedoConectarme;

  /// Tooltip del ícono del frasco, que cambia el modo de la API simulada.
  ///
  /// In es, this message translates to:
  /// **'Modo de demostración'**
  String get modoDemoTooltip;

  /// Encabezado del menú del frasco (modos de la API simulada).
  ///
  /// In es, this message translates to:
  /// **'Modo de demostración de la API'**
  String get modoDemoTitulo;

  /// Modo de la API simulada: responde con los datos de ejemplo.
  ///
  /// In es, this message translates to:
  /// **'Con datos'**
  String get modoNormal;

  /// Modo de la API simulada: responde después de 4 segundos, para ver el estado de carga.
  ///
  /// In es, this message translates to:
  /// **'Carga lenta (4 s)'**
  String get modoLento;

  /// Modo de la API simulada: simula un error de conexión.
  ///
  /// In es, this message translates to:
  /// **'Error de conexión'**
  String get modoError;

  /// Modo de la API simulada: responde sin datos, para ver el estado vacío.
  ///
  /// In es, this message translates to:
  /// **'Sin datos (vacío)'**
  String get modoVacio;

  /// Motivo de error: el teléfono no tiene conexión.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get errorSinConexion;

  /// Motivo de error: el servidor tardó más del tiempo límite.
  ///
  /// In es, this message translates to:
  /// **'La conexión tardó demasiado'**
  String get errorTiempo;

  /// Motivo de error: la respuesta del servidor no tenía el formato esperado.
  ///
  /// In es, this message translates to:
  /// **'La respuesta del servidor no se entendió'**
  String get errorFormato;

  /// Motivo de error: el servidor respondió con un código HTTP de error.
  ///
  /// In es, this message translates to:
  /// **'El servidor respondió con el código {codigo}'**
  String errorServidor(int codigo);

  /// Motivo de error: el recurso pedido no existe (HTTP 404).
  ///
  /// In es, this message translates to:
  /// **'No encontrado'**
  String get errorNoEncontrado;

  /// Destino «Inicio» de la barra de navegación inferior.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// Lema de Senda bajo el logotipo, en la portada.
  ///
  /// In es, this message translates to:
  /// **'Encuentra tu camino. Brote te acompaña en cada paso.'**
  String get portadaLema;

  /// Subtítulo de la portada que explica que es la Fase I del proyecto integrador.
  ///
  /// In es, this message translates to:
  /// **'Proyecto integrador · Fase I · dos pantallas por integrante'**
  String get portadaSubtitulo;

  /// Nota al pie de la portada sobre la API simulada y el ícono del frasco.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo servidos por una API simulada. Usa el ícono del frasco en cada pantalla para ver los estados de carga, error y vacío.'**
  String get portadaNota;

  /// Tarjeta de la portada para entrar a las pantallas de un integrante. {nombre} es su nombre.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: mis 2 pantallas'**
  String misDosPantallas(String nombre);

  /// Título del menú de un integrante. {nombre} es su nombre.
  ///
  /// In es, this message translates to:
  /// **'{nombre} · mis 2 pantallas'**
  String menuTitulo(String nombre);

  /// Rótulo en mayúsculas sobre cada pantalla del menú de un integrante.
  ///
  /// In es, this message translates to:
  /// **'PANTALLA {numero} DE 2'**
  String pantallaNDe2(int numero);

  /// Nota al pie del menú de un integrante sobre el ícono del frasco.
  ///
  /// In es, this message translates to:
  /// **'En cada pantalla, el ícono del frasco cambia el modo de la API: con datos, carga lenta, error de conexión y sin datos. Así grabas los cuatro estados.'**
  String get menuNota;

  /// Rol de María Guanca en el equipo.
  ///
  /// In es, this message translates to:
  /// **'Líder de la app'**
  String get rolMaria;

  /// Rol de Aurora Zhuma en el equipo.
  ///
  /// In es, this message translates to:
  /// **'Líder de IA y datos'**
  String get rolAurora;

  /// Rol de Steven Chininin en el equipo.
  ///
  /// In es, this message translates to:
  /// **'Líder de backend y seguridad'**
  String get rolSteven;

  /// Nombre de la pantalla «Mis carreras» en los menús.
  ///
  /// In es, this message translates to:
  /// **'Mis carreras'**
  String get misCarrerasTitulo;

  /// Descripción corta de «Mis carreras» en el menú de María.
  ///
  /// In es, this message translates to:
  /// **'Radar RIASEC y top 3 con afinidad'**
  String get misCarrerasDetalle;

  /// Nombre de la pantalla «Ficha de carrera» en los menús.
  ///
  /// In es, this message translates to:
  /// **'Ficha de carrera'**
  String get fichaTitulo;

  /// Descripción corta de la ficha de carrera en el menú de María.
  ///
  /// In es, this message translates to:
  /// **'Por qué para ti, qué se estudia y dónde'**
  String get fichaDetalle;

  /// Nombre de la pantalla «Sesión con el tutor» en los menús.
  ///
  /// In es, this message translates to:
  /// **'Sesión con el tutor'**
  String get sesionTutorTitulo;

  /// Descripción corta de la sesión con el tutor en el menú de Aurora.
  ///
  /// In es, this message translates to:
  /// **'Chat con Brote'**
  String get sesionTutorDetalle;

  /// Nombre de la pantalla «Mini retos» en los menús.
  ///
  /// In es, this message translates to:
  /// **'Mini retos'**
  String get miniRetosTitulo;

  /// Descripción corta de los mini retos en el menú de Aurora.
  ///
  /// In es, this message translates to:
  /// **'Situaciones de un día de trabajo'**
  String get miniRetosDetalle;

  /// Nombre de la pantalla «¿Dónde estudiar?» en los menús.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde estudiar?'**
  String get dondeEstudiarTitulo;

  /// Descripción corta de «¿Dónde estudiar?» en el menú de Steven.
  ///
  /// In es, this message translates to:
  /// **'Instituciones con filtros, costo y distancia'**
  String get dondeEstudiarDetalle;

  /// Nombre de la pantalla «Detalle de institución» en los menús.
  ///
  /// In es, this message translates to:
  /// **'Detalle de institución'**
  String get detalleTitulo;

  /// Descripción corta del detalle de institución en el menú de Steven.
  ///
  /// In es, this message translates to:
  /// **'Costo total y viaje en bus'**
  String get detalleDetalle;

  /// Nombre del tipo R del modelo RIASEC de Holland (Realistic).
  ///
  /// In es, this message translates to:
  /// **'Realista'**
  String get riasecR;

  /// Nombre del tipo I del modelo RIASEC de Holland (Investigative).
  ///
  /// In es, this message translates to:
  /// **'Investigador'**
  String get riasecI;

  /// Nombre del tipo A del modelo RIASEC de Holland (Artistic).
  ///
  /// In es, this message translates to:
  /// **'Artístico'**
  String get riasecA;

  /// Nombre del tipo S del modelo RIASEC de Holland (Social).
  ///
  /// In es, this message translates to:
  /// **'Social'**
  String get riasecS;

  /// Nombre del tipo E del modelo RIASEC de Holland (Enterprising).
  ///
  /// In es, this message translates to:
  /// **'Emprendedor'**
  String get riasecE;

  /// Nombre del tipo C del modelo RIASEC de Holland (Conventional).
  ///
  /// In es, this message translates to:
  /// **'Convencional'**
  String get riasecC;

  /// Tipo R en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'realista'**
  String get adjetivoR;

  /// Tipo I en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'investigador'**
  String get adjetivoI;

  /// Tipo A en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'artístico'**
  String get adjetivoA;

  /// Tipo S en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'social'**
  String get adjetivoS;

  /// Tipo E en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'emprendedor'**
  String get adjetivoE;

  /// Tipo C en minúscula, para completar la frase «Eres más …».
  ///
  /// In es, this message translates to:
  /// **'convencional'**
  String get adjetivoC;

  /// Título de la pantalla «Mis carreras».
  ///
  /// In es, this message translates to:
  /// **'Carreras que van contigo'**
  String get misCarrerasEncabezado;

  /// Subtítulo de «Mis carreras»: de qué integrante es la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 1 de María · Mis carreras'**
  String get misCarrerasSubtitulo;

  /// Etiqueta que indica que el resultado todavía puede cambiar con más sesiones.
  ///
  /// In es, this message translates to:
  /// **'Preliminar'**
  String get preliminar;

  /// Mensaje mientras se cargan las carreras recomendadas.
  ///
  /// In es, this message translates to:
  /// **'Brote está buscando tus carreras…'**
  String get misCarrerasCargando;

  /// Título del error cuando no se pudieron cargar las carreras.
  ///
  /// In es, this message translates to:
  /// **'No pude cargar tus carreras'**
  String get misCarrerasError;

  /// Título del estado vacío de «Mis carreras» (todavía no hay sesiones).
  ///
  /// In es, this message translates to:
  /// **'Completa tu primera sesión'**
  String get misCarrerasVacioTitulo;

  /// Detalle del estado vacío de «Mis carreras».
  ///
  /// In es, this message translates to:
  /// **'Cuando termines una sesión con Brote, aquí verás tu perfil y tus primeras carreras.'**
  String get misCarrerasVacioDetalle;

  /// Título de la lista de las 3 carreras con mayor afinidad.
  ///
  /// In es, this message translates to:
  /// **'Tu top 3'**
  String get tuTop3;

  /// Aviso al pie de «Mis carreras»: Senda orienta y no decide; los datos son de ejemplo.
  ///
  /// In es, this message translates to:
  /// **'Senda orienta, no decide: la elección final es tuya. Los datos de esta pantalla son un ejemplo del prototipo.'**
  String get misCarrerasAviso;

  /// Inicio de la frase del perfil dominante; va seguida de un adjetivo RIASEC. Conservar el espacio final.
  ///
  /// In es, this message translates to:
  /// **'Eres más '**
  String get eresMas;

  /// Progreso de las sesiones con Brote, por ejemplo «3 de 5 sesiones».
  ///
  /// In es, this message translates to:
  /// **'{completadas} de {total} sesiones'**
  String sesionesDeTotal(int completadas, int total);

  /// Nota bajo el radar: el perfil se completa con cada sesión.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil RIASEC se completa con cada sesión.'**
  String get perfilSeCompleta;

  /// Subtítulo de la ficha de carrera: de qué integrante es la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 2 de María · Ficha de carrera'**
  String get fichaSubtitulo;

  /// Mensaje mientras se carga la ficha de la carrera.
  ///
  /// In es, this message translates to:
  /// **'Brote está abriendo la ficha…'**
  String get fichaCargando;

  /// Título del error cuando no se pudo abrir la ficha.
  ///
  /// In es, this message translates to:
  /// **'No pude abrir la ficha'**
  String get fichaError;

  /// Título del estado vacío de la ficha de carrera.
  ///
  /// In es, this message translates to:
  /// **'Esta ficha todavía no está disponible'**
  String get fichaVacioTitulo;

  /// Detalle del estado vacío de la ficha de carrera.
  ///
  /// In es, this message translates to:
  /// **'Estamos preparando la información de esta carrera. Mientras tanto, mira las otras del top 3.'**
  String get fichaVacioDetalle;

  /// Rótulo en mayúsculas sobre el nombre de la carrera en su ficha.
  ///
  /// In es, this message translates to:
  /// **'FICHA DE CARRERA'**
  String get fichaEtiqueta;

  /// Rótulo bajo el porcentaje de afinidad de una carrera.
  ///
  /// In es, this message translates to:
  /// **'afinidad'**
  String get afinidad;

  /// Rótulo bajo las letras RIASEC del perfil ideal de la carrera.
  ///
  /// In es, this message translates to:
  /// **'perfil ideal'**
  String get perfilIdeal;

  /// Valor que se muestra cuando la carrera todavía no tiene perfil ideal.
  ///
  /// In es, this message translates to:
  /// **'Por definir'**
  String get porDefinir;

  /// Título de la explicación de Brote de por qué la carrera va con el estudiante.
  ///
  /// In es, this message translates to:
  /// **'Brote dice: por qué para ti'**
  String get broteDicePorQue;

  /// Título de la sección de materias de la carrera.
  ///
  /// In es, this message translates to:
  /// **'Qué se estudia'**
  String get queSeEstudia;

  /// Título de la sección de instituciones de Loja que ofrecen la carrera.
  ///
  /// In es, this message translates to:
  /// **'Dónde se estudia en Loja'**
  String get dondeSeEstudiaLoja;

  /// Aviso al pie de la ficha: datos de ejemplo; confirmar la oferta en cada institución.
  ///
  /// In es, this message translates to:
  /// **'Senda orienta, no decide. Datos de ejemplo del prototipo; confirma la oferta en cada institución.'**
  String get fichaAviso;

  /// Título de la pantalla de chat con Brote.
  ///
  /// In es, this message translates to:
  /// **'Sesión con Brote'**
  String get sesionTutorEncabezado;

  /// Subtítulo del chat con Brote: de qué integrante es la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 1 de Aurora · Sesión con el tutor'**
  String get sesionTutorSubtitulo;

  /// Rótulo en mayúsculas con la sesión actual, por ejemplo «SESIÓN 4 DE 5».
  ///
  /// In es, this message translates to:
  /// **'SESIÓN {sesion} DE {total}'**
  String sesionNDeTotal(int sesion, int total);

  /// Sesión con el tutor: cuántas respuestas lleva el estudiante en la sesión, debajo de «SESIÓN n DE 5». Plural con 0, 1 y varias; crece en vivo al responder.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Todavía no has respondido en esta sesión} =1{Llevas 1 respuesta en esta sesión} other{Llevas {count} respuestas en esta sesión}}'**
  String respuestasSesion(int count);

  /// Sesión con el tutor: etiqueta para el lector de pantalla (semanticsLabel) de la barra de progreso.
  ///
  /// In es, this message translates to:
  /// **'Progreso de la sesión'**
  String get progresoSesion;

  /// Aviso obligatorio de que el estudiante habla con una IA y de que solo llega texto anónimo.
  ///
  /// In es, this message translates to:
  /// **'Brote es una IA. A la IA solo llega texto anónimo.'**
  String get avisoIA;

  /// Respuesta rápida para empezar la sesión con Brote.
  ///
  /// In es, this message translates to:
  /// **'¡Estoy listo!'**
  String get estoyListo;

  /// Texto de ayuda dentro del campo donde el estudiante escribe su respuesta.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu respuesta…'**
  String get escribeRespuesta;

  /// Tooltip y etiqueta de accesibilidad del botón de enviar mensaje.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get enviar;

  /// Indicador mientras Brote prepara su respuesta.
  ///
  /// In es, this message translates to:
  /// **'Brote está escribiendo…'**
  String get broteEscribiendo;

  /// Error al enviar un mensaje a Brote. {error} es el motivo ya traducido.
  ///
  /// In es, this message translates to:
  /// **'Ahora no puedo conectarme ({error}). Tu mensaje no se perdió.'**
  String chatError(String error);

  /// Subtítulo de los mini retos: de qué integrante es la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 2 de Aurora · Mini retos de profesiones'**
  String get miniRetosSubtitulo;

  /// Mensaje mientras se cargan los mini retos.
  ///
  /// In es, this message translates to:
  /// **'Brote está preparando tus retos…'**
  String get retosCargando;

  /// Mensaje mientras se envían las respuestas de los mini retos.
  ///
  /// In es, this message translates to:
  /// **'Brote está sumando tus respuestas…'**
  String get retosEnviando;

  /// Error al enviar las respuestas de los retos. {error} es el motivo ya traducido.
  ///
  /// In es, this message translates to:
  /// **'{error}. Tus respuestas no se perdieron; reintenta para enviarlas.'**
  String retosErrorEnviar(String error);

  /// Título del estado vacío de los mini retos.
  ///
  /// In es, this message translates to:
  /// **'Hoy no hay retos nuevos'**
  String get retosVacioTitulo;

  /// Detalle del estado vacío de los mini retos.
  ///
  /// In es, this message translates to:
  /// **'Vuelve mañana: Brote te prepara situaciones nuevas cada día.'**
  String get retosVacioDetalle;

  /// Rótulo en mayúsculas con el reto actual, por ejemplo «RETO 2 DE 5».
  ///
  /// In es, this message translates to:
  /// **'RETO {numero} DE {total}'**
  String retoNDeTotal(int numero, int total);

  /// Inicio de la frase del resultado de los retos; va seguida de un tipo RIASEC. Conservar el espacio final.
  ///
  /// In es, this message translates to:
  /// **'Hoy elegiste más como '**
  String get hoyElegisteMas;

  /// Botón para volver a empezar los mini retos.
  ///
  /// In es, this message translates to:
  /// **'Repetir los retos'**
  String get repetirRetos;

  /// Subtítulo de «¿Dónde estudiar?»: de qué integrante es la pantalla y desde dónde se mide la distancia.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 1 de Steven · desde Catacocha'**
  String get dondeEstudiarSubtitulo;

  /// SnackBar al guardar una institución. {institucion} es su nombre (no se traduce).
  ///
  /// In es, this message translates to:
  /// **'{institucion} quedó en tus opciones'**
  String quedoEnOpciones(String institucion);

  /// SnackBar al quitar una institución de las opciones. {institucion} es su nombre.
  ///
  /// In es, this message translates to:
  /// **'{institucion} salió de tus opciones'**
  String salioDeOpciones(String institucion);

  /// Detalle del error cuando no se pudieron traer las ofertas.
  ///
  /// In es, this message translates to:
  /// **'No pudimos traer las ofertas. Revisa tu internet y vuelve a intentarlo.'**
  String get errorOfertas;

  /// Título del estado vacío cuando ninguna oferta cumple los filtros.
  ///
  /// In es, this message translates to:
  /// **'No hay ofertas con ese presupuesto'**
  String get sinOfertasTitulo;

  /// Detalle del estado vacío de las ofertas: cómo ver más opciones.
  ///
  /// In es, this message translates to:
  /// **'Sube el presupuesto o quita algún filtro para ver más opciones.'**
  String get sinOfertasDetalle;

  /// Botón para volver a los filtros por defecto.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtros'**
  String get quitarFiltros;

  /// Cantidad de ofertas que cumplen los filtros. Plural con 0, 1 y varias.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna opción} =1{1 opción} other{{count} opciones}}'**
  String nOpciones(int count);

  /// Aviso al pie de la lista de ofertas. {fecha} es el mes de consulta con formato del idioma.
  ///
  /// In es, this message translates to:
  /// **'Solo colegiatura: no incluye transporte, vivienda ni materiales. Datos consultados en {fecha}; confírmalos en cada institución.'**
  String avisoColegiatura(String fecha);

  /// Subtítulo del detalle de institución: de qué integrante es la pantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla 2 de Steven · costo total y bus'**
  String get detalleSubtitulo;

  /// SnackBar cuando falla guardar la oferta. {error} es el motivo ya traducido.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar: {error}'**
  String noSePudoGuardar(String error);

  /// Detalle del error cuando no se pudo traer el detalle de la institución.
  ///
  /// In es, this message translates to:
  /// **'No pudimos traer el detalle. Revisa tu internet y vuelve a intentarlo.'**
  String get errorDetalle;

  /// Título cuando la oferta ya no existe en la API.
  ///
  /// In es, this message translates to:
  /// **'Esta oferta ya no está disponible'**
  String get ofertaNoDisponibleTitulo;

  /// Detalle cuando la oferta ya no existe: qué puede hacer el estudiante.
  ///
  /// In es, this message translates to:
  /// **'Puede que la institución la haya retirado. Vuelve a la lista y elige otra opción.'**
  String get ofertaNoDisponibleDetalle;

  /// Texto del botón mientras se guarda la oferta.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get guardando;

  /// Texto del botón cuando la oferta ya está guardada; al tocarlo se quita.
  ///
  /// In es, this message translates to:
  /// **'En mis opciones · quitar'**
  String get enMisOpcionesQuitar;

  /// Texto del botón para guardar la oferta en «mis opciones».
  ///
  /// In es, this message translates to:
  /// **'Guardar en mis opciones'**
  String get guardarEnOpciones;

  /// Etiqueta de la tarjeta de una oferta guardada.
  ///
  /// In es, this message translates to:
  /// **'En mis opciones'**
  String get enMisOpciones;

  /// Rango del costo del bus. {min} y {max} son montos con formato del idioma.
  ///
  /// In es, this message translates to:
  /// **'USD {min} a {max} por trayecto'**
  String busPorTrayecto(String min, String max);

  /// Se muestra cuando la institución está en Catacocha y no hace falta viajar.
  ///
  /// In es, this message translates to:
  /// **'Sin viaje'**
  String get sinViaje;

  /// Igual que «Sin viaje», en minúscula, para ir dentro de una frase.
  ///
  /// In es, this message translates to:
  /// **'sin viaje'**
  String get sinViajeMinuscula;

  /// Se muestra cuando no se conoce la distancia desde Catacocha.
  ///
  /// In es, this message translates to:
  /// **'distancia: consultar'**
  String get distanciaConsultar;

  /// Duración del viaje en bus. {duracion} ya viene con su unidad (h, min).
  ///
  /// In es, this message translates to:
  /// **'{duracion} en bus'**
  String enBus(String duracion);

  /// Se muestra cuando la institución no publica la modalidad.
  ///
  /// In es, this message translates to:
  /// **'Modalidad: consultar'**
  String get modalidadConsultar;

  /// Se muestra cuando la institución no publica la duración.
  ///
  /// In es, this message translates to:
  /// **'Semestres: consultar'**
  String get semestresConsultar;

  /// Etiqueta del descuento para habitantes de Paltas. {porcentaje} es un número.
  ///
  /// In es, this message translates to:
  /// **'{porcentaje} % desc. Paltas'**
  String descuentoPaltas(int porcentaje);

  /// Título de la sección de costos del detalle.
  ///
  /// In es, this message translates to:
  /// **'Cuánto cuesta'**
  String get cuantoCuesta;

  /// Rótulo del costo por semestre.
  ///
  /// In es, this message translates to:
  /// **'Por semestre'**
  String get porSemestre;

  /// Rótulo del costo estimado de toda la carrera.
  ///
  /// In es, this message translates to:
  /// **'Carrera completa (estimado)'**
  String get carreraCompleta;

  /// Aclaración de qué incluye el costo estimado de la carrera.
  ///
  /// In es, this message translates to:
  /// **'Solo colegiatura (costo × semestres): no incluye transporte, vivienda ni materiales.'**
  String get soloColegiatura;

  /// Título de la sección de viaje desde Catacocha.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar desde Catacocha'**
  String get comoLlegar;

  /// Rótulo de la ciudad de la institución.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get ciudad;

  /// Rótulo de la distancia desde Catacocha.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get distancia;

  /// Valor de la ciudad cuando la institución está en Catacocha.
  ///
  /// In es, this message translates to:
  /// **'En Catacocha'**
  String get enCatacocha;

  /// Rótulo del tiempo de viaje en bus.
  ///
  /// In es, this message translates to:
  /// **'Tiempo en bus'**
  String get tiempoBus;

  /// Rótulo del costo del pasaje de bus.
  ///
  /// In es, this message translates to:
  /// **'Costo del bus'**
  String get costoBus;

  /// Fuente del dato y fecha de consulta. {fuente} es una URL y {fecha} un mes con formato.
  ///
  /// In es, this message translates to:
  /// **'Fuente: {fuente} · consultado en {fecha}. Confirma costos y cupos en la institución.'**
  String fuenteConsultado(String fuente, String fecha);

  /// Tipo de institución: pública.
  ///
  /// In es, this message translates to:
  /// **'Pública'**
  String get tipoPublica;

  /// Tipo de institución: particular.
  ///
  /// In es, this message translates to:
  /// **'Particular'**
  String get tipoParticular;

  /// Tipo de institución: instituto tecnológico.
  ///
  /// In es, this message translates to:
  /// **'Instituto'**
  String get tipoInstituto;

  /// Modalidad de estudio: presencial.
  ///
  /// In es, this message translates to:
  /// **'Presencial'**
  String get modalidadPresencial;

  /// Modalidad de estudio: en línea.
  ///
  /// In es, this message translates to:
  /// **'En línea'**
  String get modalidadEnLinea;

  /// Modalidad de estudio: presencial y en línea.
  ///
  /// In es, this message translates to:
  /// **'Presencial y en línea'**
  String get modalidadMixta;

  /// Rótulo del filtro de carrera.
  ///
  /// In es, this message translates to:
  /// **'Carrera'**
  String get carrera;

  /// Opción del filtro de carrera que muestra todas.
  ///
  /// In es, this message translates to:
  /// **'Todas las carreras'**
  String get todasCarreras;

  /// Rótulo del filtro de tipo de institución.
  ///
  /// In es, this message translates to:
  /// **'Tipo de institución'**
  String get tipoInstitucion;

  /// Rótulo del filtro de modalidad.
  ///
  /// In es, this message translates to:
  /// **'Modalidad'**
  String get modalidad;

  /// Rótulo del slider de presupuesto por semestre.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto por semestre'**
  String get presupuestoSemestre;

  /// Valor del slider de presupuesto cuando está al máximo (sin filtro).
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get sinLimite;

  /// Valor del slider de presupuesto. {monto} es un monto con formato del idioma.
  ///
  /// In es, this message translates to:
  /// **'Hasta {monto}'**
  String hastaMonto(String monto);

  /// Tooltip del menú de idioma (ícono de traducir) en cada pantalla.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get idiomaTooltip;

  /// Opción del menú de idioma: seguir el idioma del teléfono.
  ///
  /// In es, this message translates to:
  /// **'Idioma del teléfono'**
  String get idiomaTelefono;

  /// Opción del menú de idioma. Va en español en todos los idiomas, como en los ajustes del teléfono.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get idiomaEspanol;

  /// Opción del menú de idioma. Va en inglés en todos los idiomas, como en los ajustes del teléfono.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get idiomaIngles;

  /// Tooltip del botón de la portada que abre la muestra tipográfica.
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get muestraTooltip;

  /// Título de la pantalla de muestra tipográfica.
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get muestraTitulo;

  /// Subtítulo de la muestra tipográfica.
  ///
  /// In es, this message translates to:
  /// **'La fuente del cliente, empaquetada en la app'**
  String get muestraSubtitulo;

  /// Título de la tarjeta de la fuente de títulos (Fredoka).
  ///
  /// In es, this message translates to:
  /// **'Títulos · Fredoka'**
  String get muestraTitulos;

  /// Título de la tarjeta de la fuente de texto (Nunito Sans).
  ///
  /// In es, this message translates to:
  /// **'Texto · Nunito Sans'**
  String get muestraCuerpo;

  /// Rótulo de cada línea de la muestra. {familia} es el nombre de la fuente y {peso} su peso (400 a 900).
  ///
  /// In es, this message translates to:
  /// **'{familia} · peso {peso}'**
  String muestraPeso(String familia, int peso);

  /// Frase de ejemplo de la muestra tipográfica; incluye tildes, ñ y signos de apertura.
  ///
  /// In es, this message translates to:
  /// **'¿Qué carrera va contigo? Brote te acompaña: ñandú, pingüino, acción.'**
  String get muestraFrase;

  /// Nota al pie de la muestra: por qué la negrita es real.
  ///
  /// In es, this message translates to:
  /// **'Cada peso es un archivo propio, declarado con su weight en pubspec.yaml: la negrita es real, no simulada. La familia sale del tema (fontFamily en ThemeData).'**
  String get muestraNota;

  /// Mis carreras: cuántas carreras marcó el estudiante como favoritas. Plural: 0, 1 y varias.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Aún no marcas carreras favoritas} =1{1 carrera favorita} other{{count} carreras favoritas}}'**
  String carrerasFavoritas(int count);

  /// Tooltip del botón que marca una carrera como favorita.
  ///
  /// In es, this message translates to:
  /// **'Marcar {carrera} como favorita'**
  String marcarFavorita(String carrera);

  /// Tooltip del botón que quita una carrera de favoritas.
  ///
  /// In es, this message translates to:
  /// **'Quitar {carrera} de favoritas'**
  String quitarFavorita(String carrera);

  /// Botón principal de la bienvenida.
  ///
  /// In es, this message translates to:
  /// **'¡Empezar mi senda!'**
  String get appEmpezar;

  /// Botón para entrar con una cuenta creada en este teléfono.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo una cuenta'**
  String get appYaTengoCuenta;

  /// Pista bajo el lema.
  ///
  /// In es, this message translates to:
  /// **'Toca a Brote para saludar'**
  String get appTocaBrote;

  /// Respuesta de Brote al tocarlo.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Qué bueno verte.'**
  String get appSaludoBrote;

  /// Tooltip del botón X.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get appCerrar;

  /// Globo de Brote en el registro.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! ¿Cómo te llamas?'**
  String get appComoTeLlamas;

  /// Globo de Brote al escribir el nombre.
  ///
  /// In es, this message translates to:
  /// **'¡Mucho gusto, {nombre}!'**
  String appMuchoGusto(String nombre);

  /// Campo de nombre.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te llamo?'**
  String get appCampoNombre;

  /// Campo de correo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get appCampoCorreo;

  /// Campo de contraseña.
  ///
  /// In es, this message translates to:
  /// **'Contraseña (mín. 8 caracteres)'**
  String get appCampoContrasena;

  /// Tooltip del ojo.
  ///
  /// In es, this message translates to:
  /// **'Mostrar u ocultar la contraseña'**
  String get appMostrarContrasena;

  /// Casilla de mayoría de edad.
  ///
  /// In es, this message translates to:
  /// **'Tengo 18 años o más'**
  String get appMayorTitulo;

  /// Detalle de la casilla de edad.
  ///
  /// In es, this message translates to:
  /// **'Si eres menor, tu representante debe autorizar.'**
  String get appMayorDetalle;

  /// Casilla de consentimiento del representante.
  ///
  /// In es, this message translates to:
  /// **'Mi representante autoriza'**
  String get appRepresentanteTitulo;

  /// Detalle del consentimiento.
  ///
  /// In es, this message translates to:
  /// **'Para marcar en persona: soy su padre, madre o representante y autorizo el uso de Senda.'**
  String get appRepresentanteDetalle;

  /// Casilla de tratamiento de datos.
  ///
  /// In es, this message translates to:
  /// **'Acepto el uso de mis datos'**
  String get appDatosTitulo;

  /// Detalle del tratamiento de datos.
  ///
  /// In es, this message translates to:
  /// **'Mis respuestas arman mi perfil. El DECE solo las ve si doy permiso.'**
  String get appDatosDetalle;

  /// Aviso de privacidad.
  ///
  /// In es, this message translates to:
  /// **'Tus respuestas se guardan solo en este teléfono. Puedes borrar tus datos cuando quieras.'**
  String get appPrivacidad;

  /// Botón del registro.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get appCrearCuenta;

  /// Error del campo de correo.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido'**
  String get appCorreoInvalido;

  /// Error del campo de contraseña.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get appContrasenaCorta;

  /// Título de la pantalla de ingreso.
  ///
  /// In es, this message translates to:
  /// **'¡Qué bueno que volviste!'**
  String get appEntrarTitulo;

  /// Botón de ingreso.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get appEntrar;

  /// Error de ingreso.
  ///
  /// In es, this message translates to:
  /// **'El correo o la contraseña no coinciden.'**
  String get appEntrarError;

  /// Aviso al intentar entrar sin cuenta.
  ///
  /// In es, this message translates to:
  /// **'En este teléfono todavía no hay una cuenta.'**
  String get appSinCuenta;

  /// Pestaña de inicio.
  ///
  /// In es, this message translates to:
  /// **'Senda'**
  String get appTabSenda;

  /// Pestaña del tutor.
  ///
  /// In es, this message translates to:
  /// **'Brote'**
  String get appTabBrote;

  /// Pestaña del perfil RIASEC.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get appTabPerfil;

  /// Pestaña de carreras.
  ///
  /// In es, this message translates to:
  /// **'Carreras'**
  String get appTabCarreras;

  /// Etiqueta accesible de la racha.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Racha de 1 día} other{Racha de {n} días}}'**
  String appRacha(int n);

  /// Etiqueta accesible de los puntos.
  ///
  /// In es, this message translates to:
  /// **'{n} puntos'**
  String appPuntos(int n);

  /// Tooltip del corazón.
  ///
  /// In es, this message translates to:
  /// **'Apoyo y ayuda'**
  String get appApoyo;

  /// Saludo del inicio.
  ///
  /// In es, this message translates to:
  /// **'¡Hola, {nombre}!'**
  String appHola(String nombre);

  /// Sesión pendiente en el inicio.
  ///
  /// In es, this message translates to:
  /// **'Hoy toca: {tema}. ¿Vamos?'**
  String appHoyToca(String tema);

  /// Inicio con todo terminado.
  ///
  /// In es, this message translates to:
  /// **'Completaste las cinco sesiones. Mira tu perfil y tus carreras.'**
  String get appSendaCompleta;

  /// Progreso bajo las hojas.
  ///
  /// In es, this message translates to:
  /// **'Brote crece con cada sesión · {n} de {total}'**
  String appBroteCrece(int n, int total);

  /// Rótulo de la tarjeta de reto.
  ///
  /// In es, this message translates to:
  /// **'RETO RÁPIDO'**
  String get appRetoRapido;

  /// Puntos que da un reto.
  ///
  /// In es, this message translates to:
  /// **'+{n} XP'**
  String appXp(int n);

  /// Tarjeta sin retos pendientes.
  ///
  /// In es, this message translates to:
  /// **'Respondiste todos los mini retos. ¡Bien hecho!'**
  String get appRetosListos;

  /// Título del camino de sesiones.
  ///
  /// In es, this message translates to:
  /// **'Tu senda'**
  String get appTuSenda;

  /// Contador.
  ///
  /// In es, this message translates to:
  /// **'{n} de {total}'**
  String appNDeTotal(int n, int total);

  /// Aviso al tocar una sesión bloqueada.
  ///
  /// In es, this message translates to:
  /// **'Termina la sesión anterior para abrir esta.'**
  String get appSesionBloqueada;

  /// Estado accesible de una sesión.
  ///
  /// In es, this message translates to:
  /// **'Terminada'**
  String get appEstadoTerminada;

  /// Estado accesible de una sesión.
  ///
  /// In es, this message translates to:
  /// **'En curso'**
  String get appEstadoActual;

  /// Estado accesible de una sesión.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get appEstadoPendiente;

  /// Aviso amarillo de la sesión.
  ///
  /// In es, this message translates to:
  /// **'Modo guiado sin IA · elige una opción'**
  String get appModoGuiado;

  /// Primer mensaje de la sesión.
  ///
  /// In es, this message translates to:
  /// **'{saludo} Elige la opción que más se parezca a ti.'**
  String appIntroGuiado(String saludo);

  /// Enlace que abre el campo de texto.
  ///
  /// In es, this message translates to:
  /// **'Quiero contarle algo a Brote'**
  String get appContarAlgo;

  /// Respuesta de Brote a un texto libre.
  ///
  /// In es, this message translates to:
  /// **'Gracias por contármelo, lo anoté. Para armar tu perfil, elige la opción que más se parezca a ti.'**
  String get appAnotado;

  /// Derivación ante una frase de riesgo.
  ///
  /// In es, this message translates to:
  /// **'Gracias por confiar en mí. Lo que sientes importa y no tienes que cargarlo a solas. Habla hoy con el DECE de tu colegio o con un adulto de confianza. Si estás en peligro, llama al 911.'**
  String get appMensajeApoyo;

  /// Cierre de una sesión.
  ///
  /// In es, this message translates to:
  /// **'¡Sesión terminada! Tu perfil ya se actualizó.'**
  String get appSesionTerminada;

  /// Botón al terminar una sesión.
  ///
  /// In es, this message translates to:
  /// **'Ver mi perfil'**
  String get appVerPerfil;

  /// Botón al terminar una sesión.
  ///
  /// In es, this message translates to:
  /// **'Volver a mi senda'**
  String get appVolverSenda;

  /// Botón para repetir una sesión.
  ///
  /// In es, this message translates to:
  /// **'Cambiar mis respuestas'**
  String get appRepetirSesion;

  /// Subtítulo del perfil.
  ///
  /// In es, this message translates to:
  /// **'También tienes mucho de {a} y {b}. Se completa con cada sesión.'**
  String appTambienTienes(String a, String b);

  /// Etiqueta de los tres tipos más altos.
  ///
  /// In es, this message translates to:
  /// **'Top'**
  String get appTop;

  /// Perfil sin respuestas.
  ///
  /// In es, this message translates to:
  /// **'Tu radar está por crecer'**
  String get appPerfilVacioTitulo;

  /// Perfil sin respuestas.
  ///
  /// In es, this message translates to:
  /// **'Responde tu primera sesión con Brote y aquí verás tu perfil.'**
  String get appPerfilVacioDetalle;

  /// Botón de los estados vacíos.
  ///
  /// In es, this message translates to:
  /// **'Ir a mi sesión'**
  String get appEmpezarSesion;

  /// Título de la pestaña de carreras.
  ///
  /// In es, this message translates to:
  /// **'Carreras que van contigo'**
  String get appCarrerasTitulo;

  /// Carreras sin sesiones terminadas.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay recomendaciones'**
  String get appCarrerasVacioTitulo;

  /// Carreras sin sesiones terminadas.
  ///
  /// In es, this message translates to:
  /// **'Termina tu primera sesión y Brote te propondrá tres carreras.'**
  String get appCarrerasVacioDetalle;

  /// Puesto y duración de una carrera.
  ///
  /// In es, this message translates to:
  /// **'#{puesto} · {semestres}'**
  String appPuestoSemestres(int puesto, String semestres);

  /// Carrera sin duración publicada.
  ///
  /// In es, this message translates to:
  /// **'duración por consultar'**
  String get appDuracionConsultar;

  /// Explicación de una recomendación.
  ///
  /// In es, this message translates to:
  /// **'Tu lado {a} y {b} encaja con esta carrera.'**
  String appPorQue(String a, String b);

  /// Respuesta que sustenta la recomendación.
  ///
  /// In es, this message translates to:
  /// **'En la sesión {n} elegiste «{opcion}».'**
  String appElegiste(int n, String opcion);

  /// Aviso de presupuesto.
  ///
  /// In es, this message translates to:
  /// **'Ojo: ninguna opción registrada encaja con tu presupuesto o modalidad.'**
  String get appFueraDeAlcance;

  /// Botón hacia las ofertas.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde estudiar?'**
  String get appVerDondeEstudiar;

  /// Nota al pie de carreras.
  ///
  /// In es, this message translates to:
  /// **'Senda orienta, no decide. Los perfiles de las carreras son provisionales.'**
  String get appAvisoOrientacion;

  /// Botón atrás de la ficha.
  ///
  /// In es, this message translates to:
  /// **'Mis carreras'**
  String get appMisCarreras;

  /// Rótulo de la ficha.
  ///
  /// In es, this message translates to:
  /// **'FICHA DE CARRERA · #{puesto}'**
  String appFichaPuesto(int puesto);

  /// Título de la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Mi cuenta y privacidad'**
  String get appMiCuenta;

  /// Código anónimo.
  ///
  /// In es, this message translates to:
  /// **'Tu código: {codigo}'**
  String appCodigo(String codigo);

  /// Fila de idioma.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get appIdioma;

  /// Botón de copiar.
  ///
  /// In es, this message translates to:
  /// **'Copiar mi resumen para el DECE'**
  String get appCopiarResumen;

  /// Confirmación de copiado.
  ///
  /// In es, this message translates to:
  /// **'Resumen copiado. Pégalo donde quieras compartirlo.'**
  String get appResumenCopiado;

  /// Encabezado del resumen.
  ///
  /// In es, this message translates to:
  /// **'Resumen de Senda · {codigo}'**
  String appResumenTitulo(String codigo);

  /// Línea del resumen.
  ///
  /// In es, this message translates to:
  /// **'Sesiones terminadas: {n} de 5'**
  String appResumenSesiones(int n);

  /// Botón de salir.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get appCerrarSesion;

  /// Botón de borrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar mis datos'**
  String get appBorrarDatos;

  /// Confirmación de borrado.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar tu cuenta y todas tus respuestas de este teléfono? No se puede deshacer.'**
  String get appBorrarPregunta;

  /// Botón cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get appCancelar;

  /// Botón de confirmar borrado.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get appBorrar;

  /// Título de la hoja de apoyo.
  ///
  /// In es, this message translates to:
  /// **'¿Necesitas hablar con alguien?'**
  String get appApoyoTitulo;

  /// Texto de apoyo.
  ///
  /// In es, this message translates to:
  /// **'Acércate al DECE de tu colegio: su trabajo es escucharte y orientarte, con confidencialidad.'**
  String get appApoyoDece;

  /// Texto de emergencia.
  ///
  /// In es, this message translates to:
  /// **'Si estás en peligro o piensas en hacerte daño, llama al 911 ahora.'**
  String get appApoyoEmergencia;

  /// Límite de la app.
  ///
  /// In es, this message translates to:
  /// **'Senda no es un servicio de salud y no detecta todas las situaciones.'**
  String get appApoyoLimite;

  /// Cerrar la hoja de apoyo.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get appEntendido;

  /// Explicación cuando solo coincide un tipo.
  ///
  /// In es, this message translates to:
  /// **'Tu lado {a} encaja con esta carrera.'**
  String appPorQueUno(String a);

  /// Explicación cuando no coincide ningún tipo fuerte.
  ///
  /// In es, this message translates to:
  /// **'Por ahora es de las más cercanas a tus respuestas.'**
  String get appPorQueCerca;

  /// Subtítulo de las ofertas en la app real.
  ///
  /// In es, this message translates to:
  /// **'Desde Catacocha'**
  String get appDesdeCatacocha;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
