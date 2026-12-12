import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/campus_service.dart';

/// Carte du campus, recherche de lieux, position et météo.
class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key});

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  final MapController _map = MapController();
  late final Future<String> _weather = fetchTemperature();
  LatLng? _me;
  String _query = '';

  Future<void> _locate() async {
    try {
      final position = await currentPosition();
      if (!mounted) return;
      setState(() => _me = position);
      _map.move(position, 17);
    } catch (e) {
      if (!mounted) return;
      final message = e is String ? e : 'Position introuvable.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Marker _marker(LatLng point, IconData icon, Color color) => Marker(
        point: point,
        width: 36,
        height: 36,
        child: Icon(icon, color: color, size: 36),
      );

  @override
  Widget build(BuildContext context) {
    final places = campusPlaces
        .where((p) => p.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final me = _me;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus'),
        actions: [
          Center(
            child: FutureBuilder<String>(
              future: _weather,
              builder: (_, snapshot) => Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  snapshot.data ?? (snapshot.hasError ? 'Météo —' : '…'),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _locate,
        tooltip: 'Ma position',
        child: const Icon(Icons.my_location),
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              mapController: _map,
              options: const MapOptions(
                initialCenter: campusCenter,
                initialZoom: 17,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'tn.escs.smart_campus',
                ),
                MarkerLayer(
                  markers: [
                    for (final p in places)
                      _marker(p.position, Icons.location_pin, Colors.red),
                    if (me != null)
                      _marker(me, Icons.person_pin_circle, Colors.blue),
                  ],
                ),
                const SimpleAttributionWidget(
                  source: Text('OpenStreetMap contributors'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un lieu',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final p in places)
                  ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: Text(p.name),
                    subtitle: me == null
                        ? null
                        : Text(formatDistance(
                            const Distance().as(LengthUnit.Meter, me, p.position),
                          )),
                    onTap: () => _map.move(p.position, 18),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
