class AppConfig {
  /// Cuando es `true`, la app usa autenticación y almacenamiento en memoria
  /// en lugar de Firebase. Útil para probar la app antes de tener un
  /// proyecto de Firebase real configurado (google-services.json, API keys, etc).
  ///
  /// Cambia esto a `false` cuando conectes Firebase de verdad.
  static const bool useLocalTestMode = true;
}
