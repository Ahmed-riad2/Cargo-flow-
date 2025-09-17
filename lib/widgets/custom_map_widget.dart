import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class CustomMapWidget extends StatefulWidget {
  final List<Marker> markers;
  final Function(LatLng)? onLocationSelected;
  final bool showSearchBar;
  final bool showCurrentLocationButton;
  final MapController? mapController;

  const CustomMapWidget({
    super.key,
    required this.markers,
    this.onLocationSelected,
    this.showSearchBar = true,
    this.showCurrentLocationButton = true,
    this.mapController,
  });

  @override
  State<CustomMapWidget> createState() => _CustomMapWidgetState();
}

class _CustomMapWidgetState extends State<CustomMapWidget> {
  late MapController _mapController;
  final TextEditingController _searchController = TextEditingController();
  List<Marker> _currentMarkers = [];

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();
    _currentMarkers = List.from(widget.markers);
  }

  @override
  void didUpdateWidget(CustomMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.markers != widget.markers) {
      setState(() {
        _currentMarkers = List.from(widget.markers);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (widget.mapController == null) {
      _mapController.dispose();
    }
    super.dispose();
  }

  Future<void> _searchLocation() async {
    final address = _searchController.text.trim();
    if (address.isEmpty) return;

    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final location = locations.first;
        final latLng = LatLng(location.latitude, location.longitude);
        _mapController.move(latLng, 15.0);
        // Add marker for searched location
        setState(() {
          _currentMarkers.add(
            Marker(
              point: latLng,
              child: const Icon(Icons.location_pin, color: Colors.blue, size: 40),
            ),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error searching location: $e')),
        );
      }
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final position = await Geolocator.getCurrentPosition();
      final latLng = LatLng(position.latitude, position.longitude);
      _mapController.move(latLng, 15.0);
      // Add marker for current location
      setState(() {
        _currentMarkers.add(
          Marker(
            point: latLng,
            child: const Icon(Icons.my_location, color: Colors.green, size: 40),
          ),
        );
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting current location: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(51.505, -0.09), // Default to London
            initialZoom: 13.0,
            onTap: widget.onLocationSelected != null
                ? (tapPosition, point) {
                    widget.onLocationSelected!(point);
                    setState(() {
                      _currentMarkers.add(
                        Marker(
                          point: point,
                          child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                        ),
                      );
                    });
                  }
                : null,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.cargo_flow',
            ),
            MarkerLayer(markers: _currentMarkers),
          ],
        ),
        if (widget.showSearchBar)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              color: Colors.white,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search location',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _searchLocation,
                  ),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _searchLocation(),
              ),
            ),
          ),
        if (widget.showCurrentLocationButton)
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: _goToCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),
      ],
    );
  }
}
