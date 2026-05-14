import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watttime_signal.dart';

class WattTimeService {
  static const _baseUrl = 'https://api.watttime.org';
  static const _keyUsername = 'watttime_username';
  static const _keyPassword = 'watttime_password';
  static const _keyToken = 'watttime_token';

  // In-memory token cache
  static String? _cachedToken;

  // ---------- credentials ----------

  static Future<void> saveCredentials(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
    _cachedToken = null; // force re-login on next fetch
    await prefs.remove(_keyToken);
  }

  /// Returns credentials from SharedPreferences, or falls back to .env defaults.
  static Future<({String username, String password})?> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final u = prefs.getString(_keyUsername);
    final p = prefs.getString(_keyPassword);
    if (u != null && p != null) return (username: u, password: p);

    final envUser = dotenv.maybeGet('WATTTIME_USERNAME');
    final envPass = dotenv.maybeGet('WATTTIME_PASSWORD');
    if (envUser != null && envPass != null) {
      return (username: envUser, password: envPass);
    }
    return null;
  }

  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyPassword);
    await prefs.remove(_keyToken);
    _cachedToken = null;
  }

  // ---------- auth ----------

  /// Calls /login with Basic Auth and returns the Bearer token.
  static Future<String> login(String username, String password) async {
    final credentials = base64Encode(utf8.encode('$username:$password'));
    final response = await http
        .get(
          Uri.parse('$_baseUrl/login'),
          headers: {'Authorization': 'Basic $credentials'},
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['token'] as String;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyToken, token);
      _cachedToken = token;
      return token;
    } else if (response.statusCode == 401) {
      throw const WattTimeAuthException('Credenziali non valide');
    } else {
      throw WattTimeException('Errore login (${response.statusCode})');
    }
  }

  /// Returns a valid token, re-logging in if necessary.
  static Future<String> _getToken() async {
    if (_cachedToken != null) return _cachedToken!;

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_keyToken);
    if (stored != null) {
      _cachedToken = stored;
      return stored;
    }

    final creds = await loadCredentials();
    if (creds == null) {
      throw const WattTimeAuthException('Credenziali non configurate');
    }
    return login(creds.username, creds.password);
  }

  // ---------- signal index ----------

  /// Fetches the current CO2 MOER signal index for Italy.
  /// Returns null if no data point is available.
  static Future<WattTimeSignal?> fetchCo2Moer({String region = 'IT'}) async {
    final token = await _getToken();
    final response = await _getSignalIndex(token, region);

    if (response.statusCode == 401) {
      // Token expired — force re-login once
      _cachedToken = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);

      final creds = await loadCredentials();
      if (creds == null) {
        throw const WattTimeAuthException('Credenziali non configurate');
      }
      final newToken = await login(creds.username, creds.password);
      final retry = await _getSignalIndex(newToken, region);
      return _parseSignalResponse(retry);
    }

    return _parseSignalResponse(response);
  }

  static Future<http.Response> _getSignalIndex(String token, String region) {
    return http
        .get(
          Uri.parse(
            '$_baseUrl/v3/signal-index?region=$region&signal_type=co2_moer',
          ),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));
  }

  static WattTimeSignal? _parseSignalResponse(http.Response response) {
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>;
      if (data.isEmpty) return null;
      final meta = body['meta'] as Map<String, dynamic>? ?? {};
      return WattTimeSignal.fromJson(data.first as Map<String, dynamic>, meta);
    } else if (response.statusCode == 401) {
      throw const WattTimeAuthException('Token non valido');
    } else {
      throw WattTimeException('Errore API (${response.statusCode})');
    }
  }
}

class WattTimeException implements Exception {
  final String message;
  const WattTimeException(this.message);
  @override
  String toString() => message;
}

class WattTimeAuthException extends WattTimeException {
  const WattTimeAuthException(super.message);
}
