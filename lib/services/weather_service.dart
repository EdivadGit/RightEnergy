import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_day.dart';

class WeatherService {
  static const double defaultLatitude = 41.9028; // Roma (fallback)
  static const double defaultLongitude = 12.4964;

  static Future<List<WeatherDay>> fetchWeek({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(4),
      'longitude': lon.toStringAsFixed(4),
      'daily': 'weathercode,temperature_2m_max,temperature_2m_min',
      'hourly': 'shortwave_radiation',
      'forecast_days': '7',
      'timezone': 'auto',
    });

    final response =
        await http.get(uri).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('API error ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherDay.parseList(data);
  }
}
