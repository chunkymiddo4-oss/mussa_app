import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectLocationScreen extends StatefulWidget {
  final String orderId; // Tunapitisha ID ya oda ili kuisave moja kwa moja

  const SelectLocationScreen({super.key, prejudices, required this.orderId});

  @override
  State<SelectLocationScreen> createState() => _SelectLocationScreenState();
}

class _SelectLocationScreenState extends State<SelectLocationScreen> {
  // Tunaweka eneo la kuanzia (Mfano: Katikati ya jiji la Dar es Salaam)
  LatLng _selectedLocation = const LatLng(-6.7924, 39.2083); 
  final MapController _mapController = MapController();

  // Rangi za kufanana na Mussa Cake Admin Panel zako
  final Color _bg = const Color(0xFF0F0F13);
  final Color _card = const Color(0xFF16161E);
  final Color _pink = const Color(0xFFFF4081);

  // Kazi ya kuhifadhi location kwenda kwenye oda ya mteja Firestore
  Future<void> _saveLocationToFirestore() async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
        'latitude': _selectedLocation.latitude,
        'longitude': _selectedLocation.longitude,
        'delivery_address': 'Eneo lililochaguliwa kwenye Ramani', // Unaweza kubadili baadae
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📍 Eneo lako limehifadhiwa kikamilifu!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Inarudi nyuma baada ya kukamilisha
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imeshindwa kuhifadhi eneo: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Chagua Mahali Ulipo', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: _card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // ══════════════════════════════════════════════════════════════════
          // FLUTTER MAP: RAMANI YA BURE KABISA (OPEN STREET MAP)
          // ══════════════════════════════════════════════════════════════════
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedLocation,
              initialZoom: 14.0,
              // Mteja akigusa popote kwenye ramani, tunasoma eneo jipya
              onTap: (tapPosition, point) {
                setState(() {
                  _selectedLocation = point;
                });
              },
            ),
            children: [
              // Hapa ndipo picha/vigae vya ramani vinapopakizwa kutoka mtandaoni (Bure)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.mussa_app',
              ),
              // Hapa tunaweka ile Alama ya "Pin" ionekane pale mteja alipogusa
              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedLocation,
                    width: 50,
                    height: 50,
                    child: Icon(
                      Icons.location_on_rounded,
                      color: _pink,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // ══════════════════════════════════════════════════════════════════
          // KITUFE CHA CHINI CHA KUTHIBITISHA ENEO
          // ══════════════════════════════════════════════════════════════════
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                ]
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.my_location, color: _pink, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Gusa kwenye ramani ili kusogeza alama (Pin) mahali unapotaka keki iletwe.',
                          style: TextStyle(color: Colors.whiteaa, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _saveLocationToFirestore,
                      child: const Text('Thibitisha Eneo hili 📍', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}