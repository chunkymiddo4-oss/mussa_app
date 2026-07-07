// lib/screens/cakes/cake_detail_screen.dart

import 'package:flutter/material.dart';
import '../../models/cake_model.dart';
import '../../services/cart_service.dart';
import '../cart/cart_screen.dart';

class CakeDetailScreen extends StatefulWidget {
  final CakeItem cake;
  const CakeDetailScreen({super.key, required this.cake});

  @override
  State<CakeDetailScreen> createState() => _CakeDetailScreenState();
}

class _CakeDetailScreenState extends State<CakeDetailScreen> {
  static const _pink = Color(0xFFE8325A);

  final List<_SizeOption> _sizes = const [
    _SizeOption(label: 'Small',  weight: '1/2 Kg', extra: 0),
    _SizeOption(label: 'Medium', weight: '1 Kg',   extra: 10000),
    _SizeOption(label: 'Large',  weight: '2 Kg',   extra: 150000),
  ];

  int _selectedSize = 1; // Medium default
  int _quantity = 1;
  bool _isWishlisted = false;

  double get _currentPrice => widget.cake.price + _sizes[_selectedSize].extra;

  // ── Currency helper ────────────────────────────────────────────
  /// Formats a number as Tanzanian Shillings: Tsh 25,000
  String tsh(double amount) {
    final rounded = amount.round();
    final formatted = rounded.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return 'Tsh $formatted';
  }

  // ── Actions ────────────────────────────────────────────────────

  void _addToCart() {
    final size = _sizes[_selectedSize];
    CartService.instance.addItem(widget.cake, size.label, size.weight, _currentPrice, _quantity);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${widget.cake.name} added to cart!'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _pink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      action: SnackBarAction(
        label: 'View Cart',
        textColor: Colors.white,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
      ),
    ));
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildImageSection(context),
                _buildDetails(),
              ]),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context) {
    return GestureDetector(
      // ✅ ZIADA: Sasa hivi mteja akibonyeza eneo lolote la picha, inafunguka kwa ukubwa!
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CakeImageFullScreen(
              imageUrl: widget.cake.imageUrl,
              cakeName: widget.cake.name,
            ),
          ),
        );
      },
      child: SizedBox(
        height: 340,
        child: Stack(
          children: [
            // 1. Picha ya keki
            Positioned.fill(
              child: Hero(
                tag: 'cake_hero_${widget.cake.imageUrl}',
                child: Image.network(
                  widget.cake.imageUrl, 
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFFDE8E0),
                    child: const Center(child: Icon(Icons.cake, size: 100, color: _pink)),
                  ),
                ),
              ),
            ),
            
            // 2. Gradient layer ya juu (Haitazuia tena mguso)
            Positioned(
              top: 0, left: 0, right: 0, height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, 
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.3), Colors.transparent],
                  ),
                ),
              ),
            ),
            
            // 3. Kitofe cha kurudi nyuma (Back Button)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8, left: 16,
              child: GestureDetector(
                onTap: () {}, // Swallows touch event to prevent triggering full screen
                child: _iconBtn(
                  icon: Icons.arrow_back_ios_new_rounded, 
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ),
            
            // 4. Vitufe vya Favorite na Cart
            Positioned(
              top: MediaQuery.of(context).padding.top + 8, right: 16,
              child: GestureDetector(
                onTap: () {}, // Swallows touch event to prevent triggering full screen
                child: Row(
                  children: [
                    _iconBtn(
                      icon: _isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      iconColor: _isWishlisted ? _pink : Colors.black87,
                      onTap: () => setState(() => _isWishlisted = !_isWishlisted),
                    ),
                    const SizedBox(width: 10),
                    _cartIconBtn(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBtn({required IconData icon, Color iconColor = Colors.black87, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
        child: Icon(icon, color: iconColor, size: 20)));
  }

  Widget _cartIconBtn(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(width: 40, height: 40,
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]),
          child: const Icon(Icons.shopping_cart_outlined, color: Colors.black87, size: 20)),
        if (CartService.instance.itemCount > 0)
          Positioned(top: -4, right: -4,
            child: Container(width: 18, height: 18,
              decoration: const BoxDecoration(color: _pink, shape: BoxShape.circle),
              child: Center(child: Text('${CartService.instance.itemCount}',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))))),
      ]),
    );
  }

  Widget _buildDetails() {
    final cake = widget.cake;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Name + Price
        Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(cake.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(tsh(_currentPrice),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              if (cake.originalPrice > cake.price)
                Text(tsh(cake.originalPrice),
                  style: const TextStyle(fontSize: 13, color: Colors.grey, decoration: TextDecoration.lineThrough)),
            ]),
          ]),

        const SizedBox(height: 10),

        // Rating
        Row(children: [
          const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 20),
          const SizedBox(width: 4),
          Text(cake.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 4),
          Text('(${cake.reviewCount} reviews)', style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ]),

        const SizedBox(height: 16),

        // Description
        Text(cake.description, style: const TextStyle(color: Colors.grey, fontSize: 14, height: 1.6)),

        const SizedBox(height: 24),

        // Size
        const Text('Size', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 12),
        Row(children: List.generate(_sizes.length, (i) => Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < _sizes.length - 1 ? 10 : 0),
            child: _sizeChip(i))))),

        const SizedBox(height: 24),

        // Quantity
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Quantity', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
          _quantityControl(),
        ]),

        const SizedBox(height: 28),
      ]),
    );
  }

  Widget _sizeChip(int index) {
    final size = _sizes[index];
    final selected = _selectedSize == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedSize = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _pink.withOpacity(0.08) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _pink : Colors.grey.shade200, width: selected ? 2 : 1)),
        child: Column(children: [
          Text(size.label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14,
            color: selected ? _pink : Colors.black87)),
          const SizedBox(height: 2),
          Text('(${size.weight})', style: TextStyle(fontSize: 12, color: selected ? _pink : Colors.grey)),
        ])));
  }

  Widget _quantityControl() {
    return Row(children: [
      _qtyBtn(icon: Icons.remove, onTap: () { if (_quantity > 1) setState(() => _quantity--); }),
      SizedBox(width: 40, child: Text('$_quantity', textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      _qtyBtn(icon: Icons.add, onTap: () => setState(() => _quantity++), filled: true),
    ]);
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap, bool filled = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: filled ? _pink : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: filled ? _pink : Colors.grey.shade300)),
        child: Icon(icon, size: 18, color: filled ? Colors.white : Colors.black87)));
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, -4))]),
      child: SizedBox(
        width: double.infinity, height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
          onPressed: _addToCart,
          child: const Text('Add to Cart', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)))));
  }
}

class _SizeOption {
  final String label;
  final String weight;
  final double extra; 
  const _SizeOption({required this.label, required this.weight, required this.extra});
}


// ── Full Screen Viewer ─────────────────────────────────────────
class CakeImageFullScreen extends StatelessWidget {
  final String imageUrl;
  final String cakeName;

  const CakeImageFullScreen({
    super.key, 
    required this.imageUrl, 
    required this.cakeName
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(cakeName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Hero(
          tag: 'cake_hero_$imageUrl', 
          child: InteractiveViewer( 
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.network(
              imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => const Icon(Icons.cake, size: 100, color: Colors.white24),
            ),
          ),
        ),
      ),
    );
  }
}