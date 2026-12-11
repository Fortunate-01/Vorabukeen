import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class FullMapPage extends StatefulWidget {
  final LatLng center;
  final List<LatLng> pins;

  const FullMapPage({super.key, required this.center, required this.pins});

  @override
  State<FullMapPage> createState() => _FullMapPageState();
}

class _FullMapPageState extends State<FullMapPage> {
  static const Color navy = Color(0xFF10266B);
  static const Color blue = Color(0xFF0B5FFF);

  final MapController _mapController = MapController();

  void _zoom(double change) {
    final cam = _mapController.camera;
    _mapController.move(cam.center, cam.zoom + change);
  }

  void _recenter() {
    _mapController.move(widget.center, 14);
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
        ),
        child: Icon(icon, color: navy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.center,
              initialZoom: 14,
              minZoom: 2, // zoom out far enough to see the whole world
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.vorabukeen',
              ),
              MarkerLayer(
                markers: [
                  ...widget.pins.map(
                    (p) => Marker(
                      point: p,
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () {
                          // TODO: show the service for this pin
                        },
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  Marker(
                    point: widget.center,
                    width: 60,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: blue.withValues(alpha: 0.15),
                      ),
                      child: Center(
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // BACK BUTTON
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _roundButton(
                Icons.arrow_back_ios_new,
                () => Navigator.pop(context),
              ),
            ),
          ),

          // ZOOM + RECENTER BUTTONS
          Positioned(
            right: 16,
            bottom: 40,
            child: SafeArea(
              child: Column(
                children: [
                  _roundButton(Icons.my_location, _recenter),
                  const SizedBox(height: 12),
                  _roundButton(Icons.add, () => _zoom(1)),
                  const SizedBox(height: 12),
                  _roundButton(Icons.remove, () => _zoom(-1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
