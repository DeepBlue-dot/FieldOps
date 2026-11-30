enum AppEnvironment { development, production }

class Environment {
  Environment._();

  static const AppEnvironment current = AppEnvironment.development;

  static bool get isDevelopment => current == AppEnvironment.development;
  static bool get isProduction => current == AppEnvironment.production;
}
