// lib/screens/checkout/checkout_screen.dart
// ══════════════════════════════════════════════════════════════════════════════
// Collects delivery info and passes ALL fields (including GPS coords) to
// PaymentMethodScreen, which writes the canonical Firestore order document.
// ══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/cart_service.dart';
import 'payment_method_screen.dart';
import 'map_picker_screen.dart';

// ── Carries the result of the map picker back to this screen ─────────────────
class LocationResult {
  final String address;
  final double latitude;
  final double longitude;

  const LocationResult({
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _pink = Color(0xFFE8325A);
  final _cart = CartService.instance;

  // ── Delivery state ────────────────────────────────────────────────────────
  String  _name    = '';
  String  _phone   = '';
  String  _address = 'Set delivery address';

  // GPS from map picker — null until customer drops a pin
  double? _latitude;
  double? _longitude;

  DateTime?  _deliveryDate;
  TimeOfDay? _deliveryTime;
  bool       _isLoadingUser = true;

  // ── Currency helper ───────────────────────────────────────────────────────
  String _tsh(double v) {
    final s = v.round().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $s';
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  // ── Load user profile from Firestore ─────────────────────────────────────
  Future<void> _loadCurrentUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) setState(() => _isLoadingUser = false);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _name  = data['fullName']  ?? data['name'] ?? 'Customer';
          _phone = data['phone']     ?? data['phoneNumber'] ??
                   user.phoneNumber  ?? user.email!.split('@')[0];
          // Pre-fill address from profile if saved previously
          _address   = data['address']   ?? 'Set delivery address';
          _latitude  = data['latitude']  != null
              ? (data['latitude']  as num).toDouble() : null;
          _longitude = data['longitude'] != null
              ? (data['longitude'] as num).toDouble() : null;
          _isLoadingUser = false;
        });
      } else {
        setState(() {
          _name  = user.displayName ?? 'New Customer';
          _phone = user.phoneNumber ?? user.email!.split('@')[0];
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  // ── Date + time picker ────────────────────────────────────────────────────
  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      helpText: 'SELECT DELIVERY DATE',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx)
            .copyWith(colorScheme: const ColorScheme.light(primary: _pink)),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      helpText: 'SELECT DELIVERY TIME',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx)
            .copyWith(colorScheme: const ColorScheme.light(primary: _pink)),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() { _deliveryDate = date; _deliveryTime = time; });
  }

  // ── Edit contact bottom sheet ─────────────────────────────────────────────
  void _editContact() {
    final nameCtrl  = TextEditingController(text: _name);
    final phoneCtrl = TextEditingController(text: _phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Edit Contact',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _editField(ctrl: nameCtrl,  hint: 'Full Name',     icon: Icons.person_outline),
          const SizedBox(height: 14),
          _editField(ctrl: phoneCtrl, hint: 'Phone Number',  icon: Icons.phone_outlined,
              type: TextInputType.phone),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: () {
                setState(() {
                  if (nameCtrl.text.trim().isNotEmpty)
                    _name  = nameCtrl.text.trim();
                  if (phoneCtrl.text.trim().isNotEmpty)
                    _phone = phoneCtrl.text.trim();
                });
                Navigator.pop(ctx);
              },
              child: const Text('Save',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _editField({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: _pink, size: 20),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _pink, width: 1.5)),
      ),
    );
  }

  // ── Validation ────────────────────────────────────────────────────────────
  bool _validate() {
    if (_address == 'Set delivery address' || _latitude == null) {
      _snack('Please pick your delivery location on the map.');
      return false;
    }
    if (_deliveryDate == null || _deliveryTime == null) {
      _snack('Please select a delivery date and time.');
      return false;
    }
    if (_name.trim().isEmpty || _phone.trim().isEmpty) {
      _snack('Please fill in your name and phone number.');
      return false;
    }
    return true;
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ));

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: _pink)));
    }

    final items    = _cart.items;
    final itemsQty = _cart.itemCount;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Checkout',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200),
        ),
      ),
      body: Column(children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              const Text('Delivery Information',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const SizedBox(height: 14),

              // ── Contact + address card ───────────────────────────────────
              _card(child: Column(children: [
                // Name & phone row (tap to edit)
                GestureDetector(
                  onTap: _editContact,
                  child: Row(children: [
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(_name.isEmpty ? 'Tap to add name' : _name,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: _name.isEmpty
                                  ? Colors.grey.shade400
                                  : Colors.black87)),
                      const SizedBox(height: 2),
                      Text(_phone.isEmpty ? 'Tap to add phone' : _phone,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 13)),
                    ])),
                    Icon(Icons.edit_outlined, color: Colors.grey.shade400, size: 18),
                  ]),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: Colors.grey.shade100, height: 1)),

                // Map picker row
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push<LocationResult>(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MapPickerScreen()),
                    );
                    if (result != null && mounted) {
                      setState(() {
                        _address   = result.address;
                        _latitude  = result.latitude;
                        _longitude = result.longitude;
                      });
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on_outlined,
                          color: _latitude != null ? _pink : Colors.grey.shade400,
                          size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _address,
                              style: TextStyle(
                                color: _address == 'Set delivery address'
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                                fontSize: 14,
                                height: 1.5,
                                fontWeight: _address == 'Set delivery address'
                                    ? FontWeight.normal
                                    : FontWeight.w500,
                              ),
                            ),
                            // Show GPS coords as green confirmation badge
                            if (_latitude != null) ...[
                              const SizedBox(height: 4),
                              Row(children: [
                                const Icon(Icons.gps_fixed,
                                    size: 11, color: Color(0xFF10B981)),
                                const SizedBox(width: 4),
                                Text(
                                  '${_latitude!.toStringAsFixed(4)}, '
                                  '${_longitude!.toStringAsFixed(4)}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF10B981),
                                      fontWeight: FontWeight.w600),
                                ),
                              ]),
                            ],
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right,
                          color: Colors.grey.shade400, size: 20),
                    ],
                  ),
                ),
              ])),

              const SizedBox(height: 14),

              // ── Date & time card ─────────────────────────────────────────
              _card(child: GestureDetector(
                onTap: _pickDateTime,
                child: Row(children: [
                  Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Delivery Date & Time',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(
                      _deliveryDate == null
                          ? 'Choose date and time'
                          : '${_deliveryDate!.day}/${_deliveryDate!.month}/'
                            '${_deliveryDate!.year}  '
                            '${_deliveryTime!.format(context)}',
                      style: TextStyle(
                          color: _deliveryDate == null
                              ? Colors.grey.shade400
                              : Colors.black87,
                          fontSize: 13),
                    ),
                  ])),
                  Icon(Icons.calendar_month_outlined,
                      color: _deliveryDate == null
                          ? Colors.grey.shade400 : _pink,
                      size: 22),
                ]),
              )),

              const SizedBox(height: 28),

              const Text('Order Summary',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const SizedBox(height: 14),

              // ── Items + totals ───────────────────────────────────────────
              _card(child: Column(children: [
                ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(
                        '${item.cake.name} × ${item.quantity}',
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black87),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Text(_tsh(item.cake.price * item.quantity),
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                    ],
                  ),
                )),
                Divider(color: Colors.grey.shade100),
                const SizedBox(height: 6),
                _totalsRow('$itemsQty item${itemsQty == 1 ? '' : 's'}',
                    _tsh(_cart.subtotal)),
                const SizedBox(height: 8),
                _totalsRow('Delivery fee', _tsh(_cart.deliveryFee)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.grey.shade200)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    Text(_tsh(_cart.total),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _pink)),
                  ],
                ),
              ])),
              const SizedBox(height: 10),
            ]),
          ),
        ),

        // ── Proceed button ────────────────────────────────────────────────
        Container(
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4))
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              onPressed: () {
                if (!_validate()) return;

                final slot =
                    '${_deliveryDate!.day}/${_deliveryDate!.month}/'
                    '${_deliveryDate!.year} '
                    '${_deliveryTime!.format(context)}';

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentMethodScreen(
                      customerName:    _name,
                      customerPhone:   _phone,
                      deliveryAddress: _address,
                      latitude:        _latitude,    // GPS — may be null
                      longitude:       _longitude,   // GPS — may be null
                      deliverySlot:    slot,
                    ),
                  ),
                );
              },
              child: const Text('Proceed to Payment',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ]),
    );
  }

  // ── Shared card widget ───────────────────────────────────────────────────
  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3))
      ],
    ),
    child: child,
  );

  Widget _totalsRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      Text(value,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87)),
    ],
  );
}