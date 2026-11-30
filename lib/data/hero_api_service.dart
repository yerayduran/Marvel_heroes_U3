import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/hero_item.dart';

class HeroApiService {
  HeroApiService({http.Client? client, String? projectUrl, String? publishableKey})
      : _client = client ?? http.Client(),
        projectUrl = projectUrl ?? const String.fromEnvironment('SUPABASE_URL'),
        publishableKey = publishableKey ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final http.Client _client;
  final String projectUrl;
  final String publishableKey;

  // RETO UD3 A1: GET HTTPS, cabeceras, estado, lista JSON y HeroItem.fromJson.
  Future<List<HeroItem>> fetchCatalog() async {
    final baseUri = Uri.parse(projectUrl.trim());
    final uri = Uri.https(
      baseUri.host,
      '/rest/v1/hero_extras',
      {
        'select': 'hero_id,nombre,imagen_url,estadisticas,team,extra_info',
        'order': 'nombre.asc,hero_id.asc',
      },
    );

    final response = await _client.get(
      uri,
      headers: {
        'apikey': publishableKey,
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Error al cargar el catálogo: HTTP ${response.statusCode}');
    }

    final decoded = utf8.decode(response.bodyBytes);
    final List<dynamic> rows = jsonDecode(decoded) as List<dynamic>;

    return rows
        .map((row) => HeroItem.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  void close() => _client.close();
}