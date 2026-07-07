// lib/screens/checkout/map_picker_screen.dart

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'checkout_screen.dart'; // Inaruhusu kuona 'LocationResult' kutoka Checkout

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  static const _pink = Color(0xFFE8325A);

  GoogleMapController? _mapController;
  
  // Hifadhi ya eneo la kuanzia (Dar es Salaam Default)
  LatLng _cameraTargetPosition = const LatLng(-6.7924, 39.2083); 
  
  // Inafuatilia wapi mtumiaji amesogeza katikati ya ramani
  late LatLng _draggedPosition; 
  
  String _selectedAddress = "Locating you...";
  bool _isLoading = true;
  bool _isAddressLoading = false;

  @override
  void initState() {
    super.initState();
    _draggedPosition = _cameraTargetPosition;
    _determinePosition();
  }

  // ── Tafuta wapi mteja alipo kwa kutumia GPS ──────────────────────────────
  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _selectedAddress = "Location services are disabled. Please turn on GPS.";
          _isLoading = false;
        });
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _selectedAddress = "Location permission denied.";
            _isLoading = false;
          });
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _selectedAddress = "Location permissions are permanently denied.";
          _isLoading = false;
        });
      }
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      if (mounted) {
        setState(() {
          _cameraTargetPosition = LatLng(position.latitude, position.longitude);
          _draggedPosition = _cameraTargetPosition;
          _isLoading = false;
        });

        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_cameraTargetPosition, 16.0),
        );
        _getAddressFromLatLng(_cameraTargetPosition);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Badilisha Coordinate (Lat/Lng) kuwa Jina la Mtaa (Reverse Geocoding) ──
  Future<void> _getAddressFromLatLng(LatLng position) async {
    if (!mounted) return;
    setState(() => _isAddressLoading = true);

    try {
      // Timeout ya sekunde 4 inazuia app isigande kama intaneti inasumbua
      List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude).timeout(const Duration(seconds: 4));

      if (placemarks.isNotEmpty && mounted) {
        Placemark place = placemarks[0];
        setState(() {
          String street = place.street ?? "";
          String subLocality = place.subLocality ?? "";
          String locality = place.locality ?? "";

          _selectedAddress = [street, subLocality, locality]
              .where((e) => e.isNotEmpty)
              .join(", ");

          if (_selectedAddress.isEmpty) {
            _selectedAddress = "Selected Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})";
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _selectedAddress = "Custom Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})";
        });
      }
    } finally {
      if (mounted) setState(() => _isAddressLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Select Delivery Location',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context), 
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _pink))
          : Stack(
              children: [
                // 1. Google Map View
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _cameraTargetPosition,
                    zoom: 16.0,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  onCameraMove: (position) {
                    // Hifadhi coordinate bila kuweka setState hapa ili ramani isigande
                    _draggedPosition = position.target;
                  },
                  onCameraIdle: () {
                    // Ramani ikitulia kabisa, ndio tunatafuta jina la eneo mpya
                    setState(() {
                      _selectedAddress = "Loading address...";
                    });
                    _getAddressFromLatLng(_draggedPosition);
                  },
                ),

                // 2. Alama ya Pin Katikati ya Skrini
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 36),
                    child: const Icon(
                      Icons.location_on_rounded,
                      size: 44,
                      color: _pink,
                    ),
                  ),
                ),

                // 3. Kiboksi cha Chini cha Anuani na Kitufe cha Confirm
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, -2))
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Delivery Address',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                                fontSize: 13)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_city_rounded,
                                color: _pink, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedAddress,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _pink,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.grey.shade300,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26)),
                              elevation: 0,
                            ),
                            // Kitufe kinajifunga kama bado kinatafuta anuani nyuma ya pazia
                            onPressed: _isAddressLoading
                                ? null
                                : () {
                                    // Kurudisha LocationResult object kwenda CheckoutScreen
                                    Navigator.pop(
                                      context,
                                      LocationResult(
                                        address: _selectedAddress,
                                        latitude: _draggedPosition.latitude,
                                        longitude: _draggedPosition.longitude,
                                      ),
                                    );
                                  },
                            child: _isAddressLoading 
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: _pink, strokeWidth: 2),
                                  )
                                : const Text('Confirm Location',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Kitufe cha GPS (My Current Location)
                Positioned(
                  bottom: 165,
                  right: 16,
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    mini: true,
                    shape: const CircleBorder(),
                    onPressed: () {
                      setState(() => _isLoading = true);
                      _determinePosition();
                    },
                    child: const Icon(Icons.my_location, color: Colors.black87),
                  ),
                ),
              ],
            ),
    );
  }
}