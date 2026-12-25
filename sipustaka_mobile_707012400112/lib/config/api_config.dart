class ApiConfig {
  // Android Emulator -> host machine. On a physical phone, replace with the
  // laptop IPv4 address on the same Wi-Fi network.
  static const host = '10.0.2.2';
  static const port = '8001';
  static const baseUrl = 'http://$host:$port/api';
}
