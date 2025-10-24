import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationPickerMap extends StatefulWidget {
  final double? initialLat;
  final double? initialLng;
  final double? tikorLatDil;
  final double? tikorLongDil;
  final double? tikorLatBongkar;
  final double? tikorLongBongkar;
  final Function(double lat, double lng) onLocationSelected;

  const LocationPickerMap({
    super.key,
    this.initialLat,
    this.initialLng,
    this.tikorLatDil,
    this.tikorLongDil,
    this.tikorLatBongkar,
    this.tikorLongBongkar,
    required this.onLocationSelected,
  });

  @override
  State<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends State<LocationPickerMap> {
  LatLng? _picked;
  LatLng? _currentLocation;

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Kalau ada koordinat awal, langsung set
    if (widget.initialLat != null && widget.initialLng != null) {
      _picked = LatLng(widget.initialLat!, widget.initialLng!);
    }
    print("DEBUG tikor lama: ${widget.tikorLatDil}, ${widget.tikorLongDil}");
    _initLocation();
  }

  Future<void> _initLocation() async {
    // Cek permission lokasi
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    /// Ambil lokasi user saat ini
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );

    setState(() {
      _currentLocation = LatLng(pos.latitude, pos.longitude);
      _picked = _currentLocation;
    });
  }

  Future<void> _searchLocation(String query) async {
    if (query.isEmpty) return;

    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1",
    );

    final response = await http.get(
      url,
      headers: {
        "User-Agent": "flutter_map_example_app", // penting untuk Nominatim
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.isNotEmpty) {
        final lat = double.parse(data[0]["lat"]);
        final lon = double.parse(data[0]["lon"]);

        setState(() {
          _picked = LatLng(lat, lon);
        });

        // pindahin kamera map ke lokasi hasil search
        _mapController.move(_picked!, 15);
        widget.onLocationSelected(lat, lon);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentLocation == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Pilih Lokasi")),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation!,
              initialZoom: 15,
              onTap: (tapPos, point) {
                setState(() => _picked = point);
                widget.onLocationSelected(point.latitude, point.longitude);
              },
            ),
            children: [
              // map nya
              TileLayer(
                urlTemplate:
                    "https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=${dotenv.env['MAPTILER_API_KEY']}",
                userAgentPackageName: 'com.example.flutter_pln',
              ),

              // marker nya
              MarkerLayer(
                markers: [
                  // Marker Dil (Biru)
                  if (widget.tikorLatDil != null && widget.tikorLongDil != null)
                    Marker(
                      point: LatLng(widget.tikorLatDil!, widget.tikorLongDil!),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.blue,
                        size: 40,
                      ),
                    ),
                  // Marker Bongkar (Hijau)
                  if (widget.tikorLatBongkar != null &&
                      widget.tikorLongBongkar != null)
                    Marker(
                      point: LatLng(
                        widget.tikorLatBongkar!,
                        widget.tikorLongBongkar!,
                      ),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Color.fromARGB(255, 54, 243, 33),
                        size: 40,
                      ),
                    ),
                  // Marker Baru (Merah)
                  if (_picked != null)
                    Marker(
                      point: _picked!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_on,
                        color: Color.fromARGB(255, 255, 20, 3),
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Search bar di atas
          Positioned(
            top: 10,
            left: 20,
            right: 20,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Cari lokasi...",
                  prefixIcon: const Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(12),
                ),
                onSubmitted: _searchLocation,
              ),
            ),
          ),

          //Legenda di pojok bawah kiri
          Positioned(
            bottom: 80,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.blue, size: 20),
                      SizedBox(width: 4),
                      Text("Koordinat Dil"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.green, size: 20),
                      SizedBox(width: 4),
                      Text("Koordinat Bongkar"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.red, size: 20),
                      SizedBox(width: 4),
                      Text("Koordinat Baru / Posisi User"),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                if (_picked != null) {
                  Navigator.pop(context, {
                    "lat": _picked!.latitude,
                    "lng": _picked!.longitude,
                  });
                }
              },
              child: const Text("Simpan Lokasi"),
            ),
          ),
        ],
      ),
    );
  }
}
