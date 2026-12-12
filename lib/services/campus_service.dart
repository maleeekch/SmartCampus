import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Un lieu du campus.
class CampusPlace {
  const CampusPlace(this.name, this.position);
  final String name;
  final LatLng position;
}

/// Centre : ESC Sfax (à remplacer si ce n'est pas votre établissement).
const LatLng campusCenter = LatLng(34.73369, 10.70920);

/// Positions de DÉMONSTRATION autour du centre : à relever sur place.
const List<CampusPlace> campusPlaces = [
  CampusPlace('Entrée principale', LatLng(34.73340, 10.70920)),
  CampusPlace('Amphithéâtre', LatLng(34.73395, 10.70885)),
  CampusPlace('Labo Info 2', LatLng(34.73385, 10.70955)),
  CampusPlace('Bibliothèque', LatLng(34.73355, 10.70875)),
  CampusPlace('Buvette', LatLng(34.73350, 10.70965)),
];

String formatDistance(double meters) => meters < 1000
    ? '${meters.round()} m'
    : '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';

String parseTemperature(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  final current = json['current'] as Map<String, dynamic>;
  return '${(current['temperature_2m'] as num).round()} °C';
}

/// Appel à l'API réelle Open-Meteo (sans clé).
Future<String> fetchTemperature() async {
  final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '${campusCenter.latitude}',
    'longitude': '${campusCenter.longitude}',
    'current': 'temperature_2m',
  });
  final response = await http.get(uri).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) throw Exception('météo indisponible');
  return parseTemperature(response.body);
}

/// Position de l'utilisateur ; lève un message lisible en cas de refus.
Future<LatLng> currentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw 'Activez la localisation du téléphone.';
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw 'Permission de localisation refusée.';
  }
  final p = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      timeLimit: Duration(seconds: 15),
    ),
  );
  return LatLng(p.latitude, p.longitude);
}
