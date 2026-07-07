// lib/screens/cart/cart_screen.dart

import 'package:flutter/material.dart';
import '../../models/cake_model.dart';
import '../../services/cart_service.dart';
import '../checkout/checkout_screen.dart';
import '../cakes/all_cakes_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const _pink = Color(0xFFE8325A);
  final _cart = CartService.instance;

  @override
  void initState() { 
    super.initState(); 
    _cart.addListener(_refresh); 
  }

  @override
  void dispose() { 
    _cart.removeListener(_refresh); 
    super.dispose(); 
  }

  void _refresh() => setState(() {});

  // ── Currency helper ────────────────────────────────────────────
  String tsh(double amount) {
    final rounded = amount.round();
    final formatted = rounded.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $formatted';
  }

  @override
  Widget build(BuildContext context) {
    final items = _cart.items;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, 
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
                onPressed: () => Navigator.pop(context))
            : null,
        title: Column(children: [
          // 🇬🇧 KIKAPU CHANGU -> MY CART
          const Text('My Cart', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
          // 🇬🇧 KEKI -> CAKE / CAKES
          Text('${items.length} ${items.length == 1 ? 'Cake' : 'Cakes'}',
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
        centerTitle: true,
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: Colors.black87),
              onPressed: _showClearDialog),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),
      body: items.isEmpty ? _buildEmpty() : _buildCart(items),
    );
  }

  Widget _buildEmpty() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey.shade300),
      const SizedBox(height: 16),
      // 🇬🇧 KIKAPU CHAKO KIKO WAZI -> YOUR CART IS EMPTY
      const Text('Your cart is empty',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
      const SizedBox(height: 8),
      // 🇬🇧 ONGEZA KEKI... -> ADD DELICIOUS CAKES...
      Text('Add delicious cakes from Mussa Cake to start ordering!', style: TextStyle(color: Colors.grey.shade500)),
      const SizedBox(height: 24),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _pink, 
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AllCakesScreen()),
          );
        },
        // 🇬🇧 ANGALIA KEKI -> VIEW CAKES
        child: const Text('View Cakes', style: TextStyle(fontWeight: FontWeight.bold))),
    ]));
  }

  Widget _buildCart(List<CartItem> items) {
    return Column(children: [
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _cartItemCard(items[i]))),
      _buildSummary(),
    ]);
  }

  Widget _cartItemCard(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(item.cake.imageUrl, width: 80, height: 80, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(width: 80, height: 80,
              color: const Color(0xFFFDE8E0),
              child: const Icon(Icons.cake, color: _pink, size: 36)))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Text(item.cake.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                maxLines: 1, overflow: TextOverflow.ellipsis)),
            GestureDetector(
              onTap: () => _confirmDelete(item),
              child: Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 22)),
          ]),
          const SizedBox(height: 4),
          // 🇬🇧 UKUBWA -> SIZE
          Text('Size: ${item.size} (${item.weight})',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(tsh(item.price * item.quantity), 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: _pink)),
            _qtyRow(item),
          ]),
        ])),
      ]),
    );
  }

  Widget _qtyRow(CartItem item) {
    return Row(children: [
      _qtyBtn(
        icon: Icons.remove, 
        onTap: () {
          if (item.quantity > 1) {
            _cart.updateQuantity(item, item.quantity - 1);
          } else {
            _confirmDelete(item);
          }
        }),
      const SizedBox(width: 12),
      Text('${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(width: 12),
      _qtyBtn(icon: Icons.add, filled: true, onTap: () => _cart.updateQuantity(item, item.quantity + 1)),
    ]);
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap, bool filled = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: filled ? _pink : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: filled ? _pink : Colors.grey.shade300)),
        child: Icon(icon, size: 16, color: filled ? Colors.white : Colors.black87)));
  }

  Widget _buildSummary() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, -4))]),
      child: Column(children: [
        // 🇬🇧 JUMLA NDOGO -> SUBTOTAL
        _summaryRow('Subtotal', tsh(_cart.subtotal)),
        const SizedBox(height: 10),
        // 🇬🇧 GHARAMA YA USAFIRI -> DELIVERY FEE
        _summaryRow('Delivery Fee', tsh(_cart.deliveryFee)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 14),
          child: Divider(color: Colors.grey.shade200)),
        // 🇬🇧 JUMLA KUU -> TOTAL
        _summaryRow('Total', tsh(_cart.total), bold: true),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity, 
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _pink, 
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), 
              elevation: 0),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CheckoutScreen())),
            // 🇬🇧 ENDELEA KULIPIA -> PROCEED TO CHECKOUT
            child: const Text('Proceed to Checkout',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)))),
        ]),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(
        fontSize: bold ? 16 : 14,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        color: bold ? Colors.black87 : Colors.grey.shade600)),
      Text(value, style: TextStyle(
        fontSize: bold ? 18 : 14,
        fontWeight: FontWeight.bold, 
        color: bold ? _pink : Colors.black87)),
    ]);
  }

  void _confirmDelete(CartItem item) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      // 🇬🇧 ONDOA KEKI -> REMOVE CAKE
      title: const Text('Remove Cake', style: TextStyle(fontWeight: FontWeight.bold)),
      // 🇬🇧 JE, UNA UHAKIKA... -> ARE YOU SURE...
      content: Text('Are you sure you want to remove "${item.cake.name}" from your cart?'),
      actions: [
        // 🇬🇧 GHAIRI -> CANCEL
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pink, 
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () { 
            Navigator.pop(ctx); 
            _cart.removeItem(item); 
          },
          // 🇬🇧 ONDOA -> REMOVE
          child: const Text('Remove')),
      ]));
  }

  void _showClearDialog() {
    if (_cart.items.isEmpty) return;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      // 🇬🇧 SAFISHA KIKAPU -> CLEAR CART
      title: const Text('Clear Cart', style: TextStyle(fontWeight: FontWeight.bold)),
      // 🇬🇧 JE, UNA UHAKIKA... -> ARE YOU SURE...
      content: const Text('Are you sure you want to remove all cakes from your cart?'),
      actions: [
        // 🇬🇧 GHAIRI -> CANCEL
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _pink, 
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () { 
            Navigator.pop(ctx); 
            _cart.clear(); 
          },
          // 🇬🇧 FUTA ZOTE -> CLEAR ALL
          child: const Text('Clear All')),
      ]));
  }
}