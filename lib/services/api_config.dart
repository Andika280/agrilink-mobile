class ApiConfig {
  // Emulator Android mengakses localhost laptop melalui 10.0.2.2
  // Jika testing di HP fisik (satu jaringan Wi-Fi), ganti ke IP LAN laptop (misal: http://192.168.1.10:8000/api)
  static const String baseUrl = 'https://agrilinkid.sikc.my.id/api';

  // Helper agar URL foto dari Laravel (/storage/... atau 127.0.0.1:8000) terbaca di Emulator/HP
  static String formatImageUrl(String? url) {
    if (url == null || url.isEmpty) {
      return 'https://placehold.co/600x400/2E7D32/FFFFFF?text=Agrilink+ID';
    }
    final uri = Uri.parse(baseUrl);
    final origin = '${uri.scheme}://${uri.host}:${uri.port}';

    if (url.startsWith('/')) {
      return '$origin$url';
    }
    return url
        .replaceFirst('http://127.0.0.1:8000', origin)
        .replaceFirst('http://localhost:8000', origin);
  }
} 