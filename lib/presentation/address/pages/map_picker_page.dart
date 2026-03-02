import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

class MapPickerResult {
  final LatLng latLng;
  final String address;
  MapPickerResult({required this.latLng, required this.address});
}

class MapPickerPage extends StatefulWidget {
  final LatLng? initialPosition;
  const MapPickerPage({this.initialPosition, super.key});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  GoogleMapController? _mapController;

  // Default: India center — safe fallback with no permissions needed
  static const _defaultLatLng = LatLng(20.5937, 78.9629);

  LatLng _pickedLocation = _defaultLatLng;
  String _pickedAddress = 'Tap on the map to select a location';
  bool _isGeocoding = false;
  bool _locationPermissionGranted = false; // start false — map renders safely

  @override
  void initState() {
    super.initState();
    if (widget.initialPosition != null) {
      _pickedLocation = widget.initialPosition!;
      _reverseGeocode(_pickedLocation);
    }
    // Check permission separately — does NOT block map rendering
    _checkLocationPermission();
  }

  /// Only checks / requests permission. Map is already rendered by the time
  /// this resolves, so no SecurityException risk.
  Future<void> _checkLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      final granted = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
      if (mounted) setState(() => _locationPermissionGranted = granted);
      if (granted && widget.initialPosition == null) {
        _goToCurrentLocation();
      }
    } catch (_) {}
  }

  Future<void> _goToCurrentLocation() async {
    if (!_locationPermissionGranted) {
      await _checkLocationPermission();
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final latLng = LatLng(position.latitude, position.longitude);
      if (mounted) setState(() => _pickedLocation = latLng);
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      _reverseGeocode(latLng);
    } catch (_) {}
  }

  Future<void> _reverseGeocode(LatLng latLng) async {
    if (!mounted) return;
    setState(() => _isGeocoding = true);
    try {
      final placemarks =
          await placemarkFromCoordinates(latLng.latitude, latLng.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = [
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.country
        ].where((s) => s != null && s.isNotEmpty).join(', ');
        if (mounted) setState(() => _pickedAddress = parts);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _pickedAddress =
            '${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)}');
      }
    } finally {
      if (mounted) setState(() => _isGeocoding = false);
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Location'),
        actions: [
          TextButton(
            onPressed: _isGeocoding
                ? null
                : () => Navigator.of(context).pop(
                      MapPickerResult(
                        latLng: _pickedLocation,
                        address: _pickedAddress,
                      ),
                    ),
            child: const Text('Confirm',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _pickedLocation,
              zoom: widget.initialPosition != null ? 16 : 5,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: (latLng) {
              setState(() => _pickedLocation = latLng);
              _reverseGeocode(latLng);
            },
            markers: {
              Marker(
                markerId: const MarkerId('picked'),
                position: _pickedLocation,
                draggable: true,
                onDragEnd: (latLng) {
                  setState(() => _pickedLocation = latLng);
                  _reverseGeocode(latLng);
                },
              ),
            },
            // Only enable these after permission confirmed — prevents SecurityException
            myLocationEnabled: _locationPermissionGranted,
            myLocationButtonEnabled: _locationPermissionGranted,
            zoomControlsEnabled: true,
          ),
          // Address bar at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: _isGeocoding
                  ? const Center(
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _pickedAddress,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'my_location_btn',
        tooltip: 'My Location',
        onPressed: _goToCurrentLocation,
        child: const Icon(Icons.my_location),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
