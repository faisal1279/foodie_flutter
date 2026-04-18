import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'dart:convert';

class LocationSelection {
  final LatLng location;
  final String address;

  const LocationSelection({
    required this.location,
    required this.address,
  });
}

class LocationPickerPage extends StatefulWidget {
  final LatLng initialLocation;
  final String? initialAddress;

  const LocationPickerPage({
    super.key,
    required this.initialLocation,
    this.initialAddress,
  });

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  late LatLng selectedLocation;
  late String selectedAddress;
  bool isLoadingAddress = false;

  @override
  void initState() {
    super.initState();
    selectedLocation = widget.initialLocation;
    selectedAddress = widget.initialAddress ?? "Loading address...";
    _reverseGeocodeSelectedLocation();
  }

  Future<void> _reverseGeocodeSelectedLocation() async {
    setState(() {
      isLoadingAddress = true;
    });

    try {
      final uri = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${selectedLocation.latitude}&lon=${selectedLocation.longitude}",
      );
      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'Foodie Flutter App',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final displayName = data['display_name'] as String?;

        if (!mounted) return;

        setState(() {
          selectedAddress = displayName?.trim().isNotEmpty == true
              ? displayName!
              : "Address not found";
        });
      } else {
        if (!mounted) return;

        setState(() {
          selectedAddress = "Address not found";
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        selectedAddress = "Address not found";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        isLoadingAddress = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Location"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: selectedLocation,
              initialZoom: 15,
              onPositionChanged: (position, _) {
                final center = position.center;

                if (center == null) return;

                selectedLocation = center;
              },
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  _reverseGeocodeSelectedLocation();
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.foodie.app',
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.place_outlined, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Move the map and keep the pin on your delivery place",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Delivery Location",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          selectedAddress,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Lat: ${selectedLocation.latitude.toStringAsFixed(5)}, Lng: ${selectedLocation.longitude.toStringAsFixed(5)}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(
                                context,
                                LocationSelection(
                                  location: selectedLocation,
                                  address: selectedAddress,
                                ),
                              );
                            },
                            child: isLoadingAddress
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    "Confirm Location",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 46,
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
