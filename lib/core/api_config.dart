class ApiConfig {
  static const String baseUrl = 'https://api.martsystemkh.software/api/v1';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const double khrRate = 4100.0;
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '1034109875200-me9radns8l4jh6fr2aftirf3idmscntk.apps.googleusercontent.com',
  );
}
