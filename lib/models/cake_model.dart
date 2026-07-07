// lib/models/cake_model.dart

class CakeItem {
  final String name;
  final double price;           // in Tsh thousands e.g. 25000
  final double originalPrice;   // in Tsh thousands e.g. 35000
  final String imageUrl;
  final String category;
  final String description;
  final double rating;
  final int reviewCount;

  const CakeItem({
    required this.name,
    required this.price,
    required this.originalPrice,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.rating,
    required this.reviewCount,
  });
}

class CartItem {
  final CakeItem cake;
  final String size;       // 'Small' | 'Medium' | 'Large'
  final String weight;     // '1/2 Kg' | '1 Kg' | '2 Kg'
  final double price;      // price for this size in Tsh
  int quantity;

  CartItem({
    required this.cake,
    required this.size,
    required this.weight,
    required this.price,
    this.quantity = 1,
  });
}