// lib/screens/checkout/payment_method_screen.dart
// ══════════════════════════════════════════════════════════════════════════════
// Saves the complete order document so the Admin panel can read every field:
//   customerName / customerPhone / deliveryAddress / latitude / longitude /
//   deliverySlot / items / subtotal / deliveryFee / total_amount / status …
// ══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/cart_service.dart';
import '../home/home_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final String  customerName;
  final String  customerPhone;
  final String  deliveryAddress;
  final double? latitude;
  final double? longitude;
  final String  deliverySlot;

  const PaymentMethodScreen({
    super.key,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    this.latitude,
    this.longitude,
    required this.deliverySlot,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  static const _pink  = Color(0xFFE8325A);
  static const _green = Color(0xFF10B981);

  final _cart = CartService.instance;

  // 0 = Cash on Delivery  |  1 = Mobile Money  |  2 = Bank Transfer
  int  _selectedMethod = 0;
  bool _isPlacingOrder = false;

  // ── Currency helper ───────────────────────────────────────────────────────
  String _tsh(double v) {
    final s = v.round().toString()
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $s';
  }

  // ── Place Order ───────────────────────────────────────────────────────────
  Future<void> _placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _snack('Please log in before placing an order.');
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      // Build items list – admin reads 'cakeName', 'quantity', 'price'
      final List<Map<String, dynamic>> itemsPayload = _cart.items.map((item) => {
        'cakeName':  item.cake.name,
        'name':      item.cake.name,       // fallback alias
        'quantity':  item.quantity,
        'price':     item.cake.price,
        'imageUrl':  item.cake.imageUrl ?? '',
      }).toList();

      // Readable order number  e.g.  ORD-3847291
      final ts          = DateTime.now().millisecondsSinceEpoch;
      final orderNumber = 'ORD-${ts.toString().substring(6)}';

      final String paymentLabel = ['Cash on Delivery', 'Mobile Money', 'Bank Transfer'][_selectedMethod];

      // ── The canonical Firestore document ──────────────────────────────────
      final Map<String, dynamic> orderDoc = {
        // Identity
        'order_number':    orderNumber,
        'userId':          user.uid,           // 👈 KUREKEBISHWA: Hii field sasa inaendana na kule OrdersScreen!
        'customerId':      user.uid,           // admin: 'customerId'
        'user_id':         user.uid,           // admin fallback

        // Customer contact  ← the fields the admin bottom-sheet displays
        'customerName':    widget.customerName,
        'customer_name':   widget.customerName,   // fallback
        'customerPhone':   widget.customerPhone,
        'customer_phone':  widget.customerPhone,  // fallback

        // Delivery
        'deliveryAddress': widget.deliveryAddress,
        'delivery_address':widget.deliveryAddress, // fallback

        // GPS coordinates  ← admin map tile & Google Maps tap
        'latitude':        widget.latitude,
        'longitude':       widget.longitude,

        // Time slot
        'deliverySlot':    widget.deliverySlot,
        'delivery_time':   widget.deliverySlot,  // fallback

        // Payment
        'paymentMethod':   paymentLabel,
        'paymentStatus':   'Unpaid',

        // Items & totals  ← admin invoice breakdown
        'items':           itemsPayload,
        'item_count':      _cart.itemCount,
        'subtotal':        _cart.subtotal,
        'deliveryFee':     _cart.deliveryFee,
        'delivery_fee':    _cart.deliveryFee,   // fallback
        'total_amount':    _cart.total,
        'total_price':     _cart.total,         // fallback

        // Status & timestamp
        'status':          'Pending',
        'createdAt':       FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('orders').add(orderDoc);

      _cart.clear();

      if (mounted) _showSuccessDialog(orderNumber);
    } catch (e) {
      _snack('Failed to place order. Please try again.\n$e');
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  // ── Success dialog ────────────────────────────────────────────────────────
  void _showSuccessDialog(String orderNumber) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
                color: _green.withOpacity(0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: _green, size: 42)),
          const SizedBox(height: 16),
          const Text('Order Placed! 🎉',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Your order $orderNumber has been received.\n'
              'We\'ll notify you when it\'s being prepared.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              child: const Text('Back to Home',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ]),
      ),
    );
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: _pink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Payment',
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

              // ── Order summary card ──────────────────────────────────────
              _sectionTitle('Order Summary'),
              const SizedBox(height: 10),
              _card(child: Column(children: [
                _summaryRow('Customer', widget.customerName),
                const SizedBox(height: 6),
                _summaryRow('Phone', widget.customerPhone),
                const SizedBox(height: 6),
                _summaryRow('Deliver to',
                    widget.deliveryAddress, maxLines: 2),
                if (widget.latitude != null) ...[
                  const SizedBox(height: 6),
                  _summaryRow('GPS',
                      '${widget.latitude!.toStringAsFixed(5)}, '
                      '${widget.longitude!.toStringAsFixed(5)}',
                      isGps: true),
                ],
                const SizedBox(height: 6),
                _summaryRow('Delivery slot', widget.deliverySlot),
                Divider(color: Colors.grey.shade100, height: 20),
                ..._cart.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.cake.name} × ${item.quantity}',
                          style: const TextStyle(fontSize: 13,
                              color: Colors.black87),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(_tsh(item.cake.price * item.quantity),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
                Divider(color: Colors.grey.shade100, height: 20),
                _totalsRow('Subtotal',      _tsh(_cart.subtotal)),
                const SizedBox(height: 4),
                _totalsRow('Delivery fee',  _tsh(_cart.deliveryFee)),
                const SizedBox(height: 10),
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

              const SizedBox(height: 24),

              // ── Payment method selector ────────────────────────────────
              _sectionTitle('Payment Method'),
              const SizedBox(height: 10),
              _paymentOption(
                index: 0,
                icon: Icons.payments_outlined,
                label: 'Cash on Delivery',
                subtitle: 'Pay when your order arrives',
              ),
              const SizedBox(height: 10),
              _paymentOption(
                index: 1,
                icon: Icons.phone_android_outlined,
                label: 'Mobile Money',
                subtitle: 'M-Pesa / Tigo Pesa / Airtel Money',
              ),
              const SizedBox(height: 10),
              _paymentOption(
                index: 2,
                icon: Icons.account_balance_outlined,
                label: 'Bank Transfer',
                subtitle: 'NMB / CRDB / NBC',
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ),

        // ── Place Order button ────────────────────────────────────────────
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
              onPressed: _isPlacingOrder ? null : _placeOrder,
              child: _isPlacingOrder
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : Text(
                      'Place Order · ${_tsh(_cart.total)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _sectionTitle(String t) => Text(t,
      style: const TextStyle(
          fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87));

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

  Widget _summaryRow(String label, String value,
      {int maxLines = 1, bool isGps = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Text(value,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isGps ? const Color(0xFF10B981) : Colors.black87)),
        ),
      ],
    );
  }

  Widget _totalsRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
      Text(value,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
    ],
  );

  Widget _paymentOption({
    required int     index,
    required IconData icon,
    required String label,
    required String subtitle,
  }) {
    final selected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? _pink : Colors.grey.shade200,
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(
                  color: _pink.withOpacity(0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4))]
              : [BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: selected
                  ? _pink.withOpacity(0.10)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon,
                color: selected ? _pink : Colors.grey.shade500, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: selected ? _pink : Colors.black87)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey.shade500)),
            ],
          )),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                  color: selected ? _pink : Colors.grey.shade300,
                  width: selected ? 5 : 1.5),
              color: Colors.white,
            ),
          ),
        ]),
      ),
    );
  }
}