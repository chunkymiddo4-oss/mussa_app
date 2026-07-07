// lib/screens/cakes/all_cakes_screen.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui'; // Kwa ajili ya Glassmorphism (BackdropFilter)
import '../../core/theme/app_colors.dart';
import '../../models/cake_model.dart';
import '../../services/cart_service.dart';
import 'cake_detail_screen.dart';
import '../cart/cart_screen.dart';

class AllCakesScreen extends StatefulWidget {
  final String? selectedCategory;

  const AllCakesScreen({super.key, this.selectedCategory});

  @override
  State<AllCakesScreen> createState() => _AllCakesScreenState();
}

class _AllCakesScreenState extends State<AllCakesScreen> {
  static const _pink = Color(0xFFE8325A);
  String _searchQuery = '';
  late String _selectedFilter;
  final _cart = CartService.instance;
  
  // Track favorite cakes locally for premium UI feel
  final Set<String> _favoriteCakes = {};

  final List<String> _filters = const [
    'All', 'Happy Birthday', 'Wedding', 'Anniversary', 'Custom'
  ];

  // ── Currency helper ────────────────────────────────────────────
  String tsh(double amount) {
    final rounded = amount.round();
    final formatted = rounded.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return 'Tsh $formatted';
  }

  // ── FULL LIST YAKO YOTE YA KEKI (HAKUNA KILICHOPUNGUA) ──
  static const List<CakeItem> _allCakes = [
    CakeItem(name: 'Classic Chocolate',   price: 40000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636569/571cc5a3378b50f5a5cca7659f662e46_jzh8tc.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Red Velvet Dream',    price: 43000, originalPrice: 47000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636893/5e94262dca18df9d75174485e0d0ac47_ksuoss.jpg', category: 'wedding',    description: 'Classic red velvet with cream cheese frosting and a velvety smooth texture.', rating: 4.7, reviewCount: 98),
    CakeItem(name: 'Classic Chocolate',   price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636578/5dbd65e79a5fe4fb88d7e1db2ceffd2c_pzc2xk.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 40000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636571/06a9ae2a4084f1e4213f7af64039ef63_xh4y0d.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 35000, originalPrice: 40000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636570/2a74d4f5fec420f9e49e4f111afefa71_cmc3z1.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 35000, originalPrice: 40000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636569/6929f6f528601fd3028dfdd837c88219_cvk3e8.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 20000, originalPrice: 25000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414327/WhatsApp_Image_2026-04-17_at_11.22.22_zg5uqz.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 50000, originalPrice: 55000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414365/cake10_lbikt1.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Classic Chocolate',   price: 30000, originalPrice: 35000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636591/a81416537ecf4a6e60f975759d84d511_q2md8f.jpg', category: 'happy birthday', description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', rating: 4.8, reviewCount: 120),
    CakeItem(name: 'Vanilla Heaven',      price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538014/download_2_mljd45.jpg', category: 'annversary',   description: 'Light and fluffy vanilla sponge with silky buttercream frosting.', rating: 4.5, reviewCount: 75),
    CakeItem(name: 'Strawberry Bliss',    price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538006/download_13_jg8gmj.jpg', category: 'custom',      description: 'Fresh strawberry layers with whipped cream and ripe strawberries.', rating: 4.9, reviewCount: 143),
    CakeItem(name: 'Birthday Sprinkle',  price: 40000, originalPrice: 45000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636570/e39766b681f900a0398bd5440a379d0e_faikus.jpg', category: 'happy birthday',    description: 'Festive vanilla cake covered in rainbow sprinkles and confetti.', rating: 4.6, reviewCount: 82),
    CakeItem(name: 'Dark Choco Fudge',    price: 40000, originalPrice: 45000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636580/31a569038fa874432adfd6e051556312_1_kthfnh.jpg', category: 'happy birthday', description: 'Indulgent dark chocolate fudge cake with a glossy ganache topping.', rating: 4.9, reviewCount: 165),
    CakeItem(name: 'Tiramisu Delight',    price: 40000, originalPrice: 48000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538008/happy_anniversary_fault_line_cake_heart_hv5hqa.jpg', category: 'custom',      description: 'Classic Italian tiramisu flavour baked into a stunning layer cake.', rating: 4.8, reviewCount: 110),
    CakeItem(name: 'Lemon Drizzle',       price: 35000, originalPrice: 38000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538009/made_wid_love_clqamg.jpg', category: 'custom',      description: 'Zesty lemon sponge soaked in sweet lemon syrup with a tangy glaze.', rating: 4.4, reviewCount: 60),
    CakeItem(name: 'Cheesecake Classic', price: 50000, originalPrice: 55000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538012/Graduation_Cakes_Ideas_yaci3z.jpg', category: 'annversary',    description: 'Creamy New York-style cheesecake on a buttery biscuit base.', rating: 4.7, reviewCount: 130),
    CakeItem(name: 'Choco Truffle',      price: 30000, originalPrice: 46000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636585/1e4d06967c0d727101d0c912dfc6dcf1_jqsbpy.jpg', category: 'happy birthday', description: 'Decadent chocolate truffle cake with layers of chocolate mousse.', rating: 4.9, reviewCount: 178),
    CakeItem(name: 'Mango Mousse',        price: 30000, originalPrice: 36000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538009/download_4_xp2qbk.jpg', category: 'custom',      description: 'Light and tropical mango mousse cake with a coconut biscuit base.', rating: 4.6, reviewCount: 88),
    CakeItem(name: 'Coconut Cream',      price: 50000, originalPrice: 55000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538010/download_3_ttfr5n.jpg', category: 'annversary',   description: 'Soft vanilla cake filled with coconut cream and toasted coconut flakes.', rating: 4.3, reviewCount: 55),
    CakeItem(name: 'Opera Cake',          price: 300000, originalPrice: 300000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636895/d7fdf719d42166abdf4c1d2fffbd3bf3_mtfhfg.jpg', category: 'wedding',    description: 'Classic French opera cake with coffee buttercream and chocolate ganache.', rating: 4.8, reviewCount: 95),
    CakeItem(name: 'Blueberry Swirl',    price: 30000, originalPrice: 42000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538009/download_12_sngf7j.jpg', category: 'custom',      description: 'Moist vanilla cake swirled with fresh blueberry compote.', rating: 4.5, reviewCount: 70),
    CakeItem(name: 'Hazelnut Praline',   price: 40000, originalPrice: 48000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636569/2483f23a0343c3247c4644e7bbadbc6b_f0nmd4.jpg', category: 'happy birthday', description: 'Chocolate cake layered with hazelnut praline cream and crunchy praline pieces.', rating: 4.7, reviewCount: 102),
    CakeItem(name: 'Bento Cake',         price: 30000, originalPrice: 37000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538010/download_11_irns8h.jpg', category: 'custom', description: 'Adorable mini bento-style cake, perfect for a personal celebration.', rating: 4.5, reviewCount: 64),
    CakeItem(name: 'Raspberry Torte',    price: 40000, originalPrice: 45000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538017/download_9_abh89b.jpg', category: 'custom', description: 'Elegant raspberry torte with almond sponge and raspberry jam layers.', rating: 4.6, reviewCount: 77),
    CakeItem(name: 'Matcha Green',       price: 40000, originalPrice: 49000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636586/974c58d9e2d0cc6b4bc3351efaee73e1_lkxxdj.jpg', category: 'custom', description: 'Earthy Japanese matcha cake with white chocolate cream filling.', rating: 4.4, reviewCount: 59),
    CakeItem(name: 'Triple Chocolate',   price: 40000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414365/cake1_p6jdwb.jpg', category: 'happy birthday', description: 'Dark, milk, and white chocolate layers in one spectacular cake.', rating: 4.9, reviewCount: 200),
    CakeItem(name: 'Triple Chocolate',   price: 60000, originalPrice: 65000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636591/999daaae11c544347042bc03d7df964b_vlsjwu.jpg', category: 'happy birthday', description: 'Dark, milk, and white chocolate layers in one spectacular cake.', rating: 4.9, reviewCount: 200),
    CakeItem(name: 'Carrot Walnut',      price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538014/download_2_mljd45.jpg', category: 'annversary', description: 'Spiced carrot cake with walnuts and a smooth cream cheese frosting.', rating: 4.5, reviewCount: 83),
    CakeItem(name: 'Peach Melba',        price: 35000, originalPrice: 38000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636586/9745af2bd7d4406ceeb2fd2878dc963d_dmqpxz.jpg', category: 'custom', description: 'Soft peach cake with raspberry coulis and vanilla cream.', rating: 4.4, reviewCount: 52),
    CakeItem(name: 'Butter Cream Swirl', price: 22000, originalPrice: 30000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538008/happy_anniversary_fault_line_cake_heart_hv5hqa.jpg', category: 'annversary', description: 'Classic vanilla cake adorned with beautiful buttercream swirls.', rating: 4.3, reviewCount: 48),
    CakeItem(name: 'Black Forest',        price: 20000, originalPrice: 30000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.37_we1xqp.jpg', category: 'happy birthday', description: 'German Black Forest cake with cherries, cream, and chocolate shavings.', rating: 4.8, reviewCount: 135),
    CakeItem(name: 'Oreo Cheesecake',    price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538014/Bolo_formatura_eilqfd.jpg', category: 'annversary', description: 'Creamy cheesecake on an Oreo crust with Oreo crumble topping.', rating: 4.8, reviewCount: 148),
    CakeItem(name: 'Pistachio Rose',     price: 150000, originalPrice: 150000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636579/910eb39cec0aab62b76cc18cb688008b_qx5hsl.jpg', category: 'wedding',    description: 'Exotic pistachio sponge with rose water cream and crushed pistachios.', rating: 4.7, reviewCount: 91),
    CakeItem(name: 'Pineapple Upside',   price: 40000, originalPrice: 49000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636569/0ede8abaa4d51b3db1e4c85998e5c53d_zz02x4.jpg', category: 'custom', description: 'Caramelised pineapple upside-down cake with a buttery brown sugar glaze.', rating: 4.3, reviewCount: 43),
    CakeItem(name: 'Vanilla Bean',       price: 50000, originalPrice: 55000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538015/download_1_eglw4b.jpg', category: 'annversary', description: 'Pure vanilla bean cake with a delicate flavour and soft crumb.', rating: 4.4, reviewCount: 57),
    CakeItem(name: 'Salted Caramel',     price: 20000, originalPrice: 27000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414325/WhatsApp_Image_2026-04-17_at_11.22.37_1_bdc6yd.jpg', category: 'happy birthday', description: 'Indulgent salted caramel cake with layers of caramel sauce and sea salt flakes.', rating: 4.8, reviewCount: 119),
    CakeItem(name: 'Cherry Blossom',     price: 300000, originalPrice: 300000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636894/b68b22f9d55e921610fa26dfed52bd7b_eprejn.jpg', category: 'wedding',    description: 'Delicate cherry blossom cake inspired by Japanese sakura season.', rating: 4.6, reviewCount: 86),
    CakeItem(name: 'Espresso Choco',     price: 30000, originalPrice: 38000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.30_aucoqu.jpg', category: 'happy birthday', description: 'Bold espresso chocolate cake for coffee and chocolate lovers.', rating: 4.7, reviewCount: 107),
    CakeItem(name: 'Galaxy Cake',        price: 500000, originalPrice: 500000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414364/cake4_f7hdxk.jpg', category: 'wedding',    description: 'Stunning galaxy-themed cake with swirling cosmic colours and edible stars.', rating: 4.9, reviewCount: 210),
    CakeItem(name: 'Naked Layer Cake',   price: 90000, originalPrice: 94000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538017/download_7_zt08qa.jpg', category: 'annversary', description: 'Rustic naked cake with exposed layers and seasonal fruit topping.', rating: 4.6, reviewCount: 74),
    CakeItem(name: 'Kiwi Tart',          price: 25000, originalPrice: 35000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636571/13b401207fa96c32e687746b988c1210_dmeol2.jpg', category: 'custom', description: 'Fresh kiwi tart on a crisp pastry base with vanilla custard.', rating: 4.4, reviewCount: 51),
    CakeItem(name: 'White Choco Berry',   price: 50000, originalPrice: 60000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414367/picha18_mva6d9.jpg', category: 'happy birthday', description: 'White chocolate cake with mixed berry compote and white ganache drip.', rating: 4.7, reviewCount: 93),
    CakeItem(name: 'Fondant Wedding',    price: 75000, originalPrice: 75000, imageUrl:  'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414324/WhatsApp_Image_2026-04-17_at_11.22.38_zredgc.jpg', category: 'wedding',    description: 'Elegant multi-tier fondant wedding cake, customisable for your special day.', rating: 5.0, reviewCount: 240),
    CakeItem(name: 'Lotus Biscoff',      price: 15000, originalPrice: 20000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414324/WhatsApp_Image_2026-04-17_at_11.22.37_2_xrudmt.jpg', category: 'custom', description: 'Lotus Biscoff spread layered through a moist sponge with caramelised biscuit crunch.', rating: 4.9, reviewCount: 185),
    CakeItem(name: 'Strawberry Short',   price: 25000, originalPrice: 36000, imageUrl:  'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.35_1_bm0rlq.jpg', category: 'custom', description: 'Classic strawberry shortcake with fresh cream and ripe strawberries.', rating: 4.5, reviewCount: 68),
    CakeItem(name: 'Almond Brittle',     price: 25000, originalPrice: 30000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.29_v378pc.jpg', category: 'custom', description: 'Moist almond sponge topped with crunchy almond brittle and caramel glaze.', rating: 4.6, reviewCount: 79),
    CakeItem(name: 'New York Cheese',    price: 85000, originalPrice: 90000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538017/download_8_ed3kpm.jpg', category: 'annversary', description: 'Authentic New York baked cheesecake — dense, creamy, and utterly satisfying.', rating: 4.8, reviewCount: 155),
    CakeItem(name: 'Choco Lava',         price: 45000, originalPrice: 50000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414366/picha16_huqbli.jpg', category: 'happy birthday', description: 'Warm chocolate lava cake with a molten chocolate centre.', rating: 4.9, reviewCount: 190),
    CakeItem(name: 'Passionfruit Cake',   price: 35000, originalPrice: 43000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.27_qmnfxf.jpg', category: 'custom', description: 'Tropical passionfruit cake with a vibrant yellow curd filling.', rating: 4.5, reviewCount: 66),
    CakeItem(name: 'Confetti Cake',      price: 50000, originalPrice: 52000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538019/download_bb4xv3.jpg', category: 'annversary', description: 'Fun and colourful confetti cake loaded with rainbow sprinkles inside and out.', rating: 4.5, reviewCount: 72),
    CakeItem(name: 'Mocha Swirl',        price: 75000, originalPrice: 80000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414366/picha14_bxzxxv.jpg', category: 'happy birthday', description: 'Coffee and chocolate swirl cake with a mocha buttercream frosting.', rating: 4.7, reviewCount: 101),
    CakeItem(name: 'Lavender Honey',     price: 15000, originalPrice: 19000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414326/WhatsApp_Image_2026-04-17_at_11.22.22_1_puy4hi.jpg', category: 'custom', description: 'Fragrant lavender honey cake with a soft purple hue and floral flavour.', rating: 4.6, reviewCount: 84),
    CakeItem(name: 'Churro Cake',        price: 15000, originalPrice: 18000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414325/WhatsApp_Image_2026-04-17_at_11.22.36_1_zxup59.jpg', category: 'custom', description: 'Inspired by the classic Spanish churro — cinnamon sugar and dulce de leche.', rating: 4.7, reviewCount: 96),
    CakeItem(name: 'Dragonfruit',        price: 35000, originalPrice: 56000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414366/picha15_jmbqfb.jpg', category: 'custom', description: 'Vibrant dragonfruit cake with a stunning pink colour and subtle tropical flavour.', rating: 4.7, reviewCount: 108),
    CakeItem(name: 'Velvet Cheese',      price: 70000, originalPrice: 75000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538020/download_6_duck0g.jpg', category: 'annversary', description: 'Red velvet and cheesecake combined into one irresistible layered dessert.', rating: 4.8, reviewCount: 126),
    CakeItem(name: 'Mint Choco Chip',    price: 55000, originalPrice: 60000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414368/picha19_bxxpgf.jpg', category: 'happy birthday', description: 'Cool and refreshing mint chocolate chip cake for a unique flavour experience.', rating: 4.6, reviewCount: 81),
    CakeItem(name: 'Ombre Rose Cake',    price: 60000, originalPrice: 60000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1776414325/WhatsApp_Image_2026-04-17_at_11.22.39_1_frt732.jpg', category: 'wedding',    description: 'Breathtaking ombre rose cake handcrafted with hundreds of buttercream petals.', rating: 5.0, reviewCount: 230),
    CakeItem(name: 'Honeycomb Crunch',   price: 40000, originalPrice: 47000, imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538013/Baby_Shower_ideas_Cake_1_vzydaa.jpg', category: 'custom', description: 'Honey sponge cake topped with golden honeycomb pieces and caramel drizzle.', rating: 4.7, reviewCount: 113),
  ];

  List<CakeItem> get _filtered => _allCakes.where((c) {
    final matchSearch = c.name.toLowerCase().contains(_searchQuery.toLowerCase());
    final matchFilter = _selectedFilter == 'All' || c.category == _selectedFilter.toLowerCase();
    return matchSearch && matchFilter;
  }).toList();

  @override
  void initState() {
    super.initState();
    _cart.addListener(_refresh);
    if (widget.selectedCategory != null) {
      final raw = widget.selectedCategory!;
      _selectedFilter = raw.substring(0, 1).toUpperCase() + raw.substring(1).toLowerCase();
    } else {
      _selectedFilter = 'All';
    }
  }

  @override
  void dispose() { _cart.removeListener(_refresh); super.dispose(); }
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final cakes = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Mussa Cakes Collection', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 19, letterSpacing: 0.5)),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.shopping_bag_outlined, color: Colors.black87, size: 26), 
                if (_cart.itemCount > 0)
                  Positioned(top: -2, right: -2,
                    child: Container(width: 16, height: 16,
                      decoration: const BoxDecoration(color: _pink, shape: BoxShape.circle),
                      child: Center(child: Text('${_cart.itemCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))))),
              ]))),
        ],
      ),
      body: Column(children: [
        // ── Search & Animated Filters ─────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(children: [
            Container(
              height: 48,
              decoration: BoxDecoration(color: const Color(0xFFFAF5F0), borderRadius: BorderRadius.circular(14)),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search delicious cakes...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 22),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14)))),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final f = _filters[i];
                  final active = _selectedFilter == f;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? _pink : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: active ? [BoxShadow(color: _pink.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : [],
                        border: Border.all(color: active ? _pink : Colors.grey.shade200)),
                      child: Text(f, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                        color: active ? Colors.white : Colors.grey.shade700))));
                 })),
          ])),

        // ── Results Bar ───────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${cakes.length} signature cakes', style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w600)),
              Icon(Icons.tune_rounded, size: 20, color: Colors.grey.shade600), 
            ],
          ),
        ),

        // ── Grid kwa ajili ya Keki ────────────────────────────
        Expanded(
          child: cakes.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.cake_outlined, size: 70, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text('No sweet matches found', style: TextStyle(color: Colors.grey.shade400, fontSize: 15, fontWeight: FontWeight.w500))]))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: cakes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 14, 
                    mainAxisSpacing: 16, 
                    childAspectRatio: 0.74 
                  ),
                  itemBuilder: (_, i) => _buildPremiumCakeCard(cakes[i]))),
      ]),
    );
  }

  Widget _buildPremiumCakeCard(CakeItem cake) {
    final isFav = _favoriteCakes.contains(cake.name);
    final capitalizedCategory = cake.category.isNotEmpty 
        ? cake.category.substring(0, 1).toUpperCase() + cake.category.substring(1) 
        : '';

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CakeDetailScreen(cake: cake))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(22), 
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A1521).withOpacity(0.05), 
              blurRadius: 16, 
              offset: const Offset(0, 8),
            )
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              // BWEBWE 1: Hero Animation kwa ajili ya Transition ya kipekee
              Hero(
                tag: 'cake_image_${cake.name}',
                child: CachedNetworkImage(
                  imageUrl: cake.imageUrl,
                  fit: BoxFit.cover,
                  memCacheWidth: 380,
                  // BWEBWE 2: Shimmer / Placeholder inayong'aa
                  placeholder: (_, __) => Container(
                    color: Colors.grey.shade100,
                    child: const Center(child: Icon(Icons.bakery_dining_rounded, color: Colors.grey, size: 32)),
                  ),
                  errorWidget: (_, __, ___) => Container(color: const Color(0xFFFDE8E0), child: const Icon(Icons.cake, size: 40, color: _pink)),
                ),
              ),

              // BWEBWE 3: Glassmorphic Category Badge
              Positioned(
                top: 10, 
                left: 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      color: Colors.white.withOpacity(0.75),
                      child: Text(capitalizedCategory,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black87, letterSpacing: 0.3))),
                  ),
                ),
              ),

              // BWEBWE 4: Wishlist / Heart Button iliyochangamka
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isFav) _favoriteCakes.remove(cake.name);
                      else _favoriteCakes.add(cake.name);
                    });
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                      child: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        key: ValueKey<bool>(isFav),
                        color: isFav ? _pink : Colors.grey.shade700,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),

              // Floating Plus Button (Add to Cart)
              Positioned(
                bottom: 8, 
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    CartService.instance.addItem(cake, 'Medium', '1 Kg', cake.price + 5000, 1);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Row(children: [
                        const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Text('${cake.name} added to bag'),
                      ]),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF1E1E24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
                  },
                  child: Container(
                    width: 34, 
                    height: 34,
                    decoration: const BoxDecoration(
                      color: _pink, 
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _pink, blurRadius: 6, offset: Offset(0, 2))]
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 20))),
              ),
            ])),

          // Sehemu ya Chini (Maelezo na Bei)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cake.name,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.2),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tsh(cake.price),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _pink)),
                  if (cake.originalPrice > cake.price)
                    Text(tsh(cake.originalPrice),
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade400, decoration: TextDecoration.lineThrough, fontWeight: FontWeight.w500)),
                ],
              ),
            ])),
        ])));
  }
}