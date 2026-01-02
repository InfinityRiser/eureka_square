// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Eureka Square';

  @override
  String get welcomeBack => 'Bienvenido de Nuevo';

  @override
  String get signInToContinue => 'Inicia sesión para continuar a Eureka Square';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get enterYourEmail => 'Ingresa tu correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get enterYourPassword => 'Ingresa tu contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu Contraseña?';

  @override
  String get signIn => 'Iniciar Sesión';

  @override
  String get orContinueWith => 'o continúa con';

  @override
  String get dontHaveAccount => '¿No tienes una cuenta?';

  @override
  String get signUp => 'Registrarse';

  @override
  String get createAccount => 'Crear Cuenta';

  @override
  String get signUpToGetStarted => 'Regístrate para comenzar con Eureka Square';

  @override
  String get fullName => 'Nombre Completo';

  @override
  String get enterYourFullName => 'Ingresa tu nombre completo';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get reEnterPassword => 'Vuelve a ingresar tu contraseña';

  @override
  String get agreeToTerms =>
      'Acepto los Términos de Servicio y la Política de Privacidad';

  @override
  String get termsOfService => 'Términos de Servicio';

  @override
  String get privacyPolicy => 'Política de Privacidad';

  @override
  String get alreadyHaveAccount => '¿Ya tienes una cuenta?';

  @override
  String get resetPassword => 'Restablecer Contraseña';

  @override
  String get sendResetLink => 'Enviar Enlace de Restablecimiento';

  @override
  String get checkYourEmail => 'Revisa tu Correo';

  @override
  String get resetLinkSent => 'Hemos enviado un enlace de restablecimiento a:';

  @override
  String get openEmailApp => 'Abrir Correo';

  @override
  String get didntReceiveEmail => '¿No recibiste el correo? Reenviar';

  @override
  String get backToSignIn => 'Volver a Iniciar Sesión';

  @override
  String get home => 'Inicio';

  @override
  String get explore => 'Explorar';

  @override
  String get favorites => 'Favoritos';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Configuración';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get goodMorning => 'Buenos Días';

  @override
  String get goodAfternoon => 'Buenas Tardes';

  @override
  String get goodEvening => 'Buenas Noches';

  @override
  String get quickActions => 'Acciones Rápidas';

  @override
  String get recentActivity => 'Actividad Reciente';

  @override
  String get featured => 'Destacado';

  @override
  String get search => 'Buscar';

  @override
  String get create => 'Crear';

  @override
  String get saved => 'Guardado';

  @override
  String get history => 'Historial';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get pushNotifications => 'Notificaciones Push';

  @override
  String get biometricLogin => 'Inicio Biométrico';

  @override
  String get changePassword => 'Cambiar Contraseña';

  @override
  String get clearCache => 'Limpiar Caché';

  @override
  String get downloadMyData => 'Descargar Mis Datos';

  @override
  String get appVersion => 'Versión de la App';

  @override
  String get deleteAccount => 'Eliminar Cuenta';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get edit => 'Editar';

  @override
  String get errorOccurred => 'Ocurrió un error';

  @override
  String get tryAgain => 'Intentar de Nuevo';

  @override
  String get noInternetConnection => 'Sin conexión a internet';

  @override
  String get loading => 'Cargando...';

  @override
  String get emailRequired => 'El correo es requerido';

  @override
  String get invalidEmail => 'Por favor ingresa un correo válido';

  @override
  String get passwordRequired => 'La contraseña es requerida';

  @override
  String passwordTooShort(int count) {
    return 'La contraseña debe tener al menos $count caracteres';
  }

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get nameRequired => 'El nombre es requerido';

  @override
  String welcomeUser(String name) {
    return '¡Bienvenido, $name!';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
      zero: 'Sin elementos',
    );
    return '$_temp0';
  }
}
