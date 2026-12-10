enum AppMode { singleSalon, multiSalon }

abstract class AppConfig {
  // Set via --dart-define=APP_MODE=single|multi
  static const AppMode mode =
      String.fromEnvironment('APP_MODE', defaultValue: 'single') == 'multi'
          ? AppMode.multiSalon
          : AppMode.singleSalon;

  /// Used in single mode. In multi mode the user selects a salon at runtime.
  static const String fixedSalonId = String.fromEnvironment(
    'SALON_ID',
    defaultValue: 'salon_default',
  );

  static bool get isSingleSalon => mode == AppMode.singleSalon;
  static bool get isMultiSalon => mode == AppMode.multiSalon;
}
