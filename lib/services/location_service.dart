import 'package:geolocator/geolocator.dart';
import 'weather_service.dart';

enum LocationStatus { gps, fallback, denied, deniedForever, serviceDisabled }

class LocationResult {
  final double lat;
  final double lon;
  final LocationStatus status;

  const LocationResult({
    required this.lat,
    required this.lon,
    required this.status,
  });

  bool get isGps => status == LocationStatus.gps;
}

/// Singleton che risolve e mette in cache la posizione GPS.
/// Entrambe le schermate usano questa istanza: la richiesta di permesso
/// viene mostrata una sola volta.
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Future<LocationResult>? _cached;

  Future<LocationResult> resolve() => _cached ??= _doResolve();

  /// Invalida la cache (es. quando l'app torna in foreground dopo che
  /// l'utente ha modificato i permessi nelle Impostazioni di sistema).
  void invalidate() => _cached = null;

  Future<LocationResult> _doResolve() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return _def(LocationStatus.serviceDisabled);

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return _def(LocationStatus.deniedForever);
      }
      if (permission == LocationPermission.denied) {
        return _def(LocationStatus.denied);
      }

      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.medium),
        ).timeout(const Duration(seconds: 10));
        return LocationResult(
            lat: pos.latitude,
            lon: pos.longitude,
            status: LocationStatus.gps);
      } catch (_) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          return LocationResult(
              lat: last.latitude,
              lon: last.longitude,
              status: LocationStatus.gps);
        }
        return _def(LocationStatus.fallback);
      }
    } catch (_) {
      return _def(LocationStatus.fallback);
    }
  }

  LocationResult _def(LocationStatus s) => LocationResult(
        lat: WeatherService.defaultLatitude,
        lon: WeatherService.defaultLongitude,
        status: s,
      );
}
