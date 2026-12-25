class ApiConfig {
  static const ip = String.fromEnvironment(
    'API_HOST',
    defaultValue: '10.0.2.2',
  );
  static const port = String.fromEnvironment('API_PORT', defaultValue: '8000');
  static const baseUrl = 'http://$ip:$port/api';
}
