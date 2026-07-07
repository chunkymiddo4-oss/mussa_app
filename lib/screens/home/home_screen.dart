// lib/screens/home/home_screen_improved.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../models/cake_model.dart';
import '../../services/cart_service.dart';
import '../cakes/all_cakes_screen.dart';
import '../cakes/cake_detail_screen.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';
import '../orders/order_screen.dart'; 
import '../milestones/milestones_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, this.userName = 'Mussa'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _pink = Color(0xFFE8325A);
  int _selectedIndex = 0;
  final _cart = CartService.instance;
  final _refreshController = RefreshController(initialRefresh: false);

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Map<String, String> _previousOrderStatuses = {};
  bool _isFirstLoad = true;
  
  // 🆕 NEW: Search and filter state
  String _searchQuery = '';
  List<CakeItem> _filteredCakes = [];
  bool _isSearching = false;

  @override
  void initState() { 
    super.initState(); 
    _cart.addListener(_refresh); 
    _listenToMyOrderUpdates(); 
    _initializeDefaultCategories();
    _filteredCakes = _catalogue;
  }

  @override
  void dispose() { 
    _cart.removeListener(_refresh);
    _refreshController.dispose();
    super.dispose(); 
  }

  void _refresh() => setState(() {});

  // 🆕 NEW: Pull-to-refresh handler
  void _onRefresh() async {
    try {
      await Future.delayed(const Duration(milliseconds: 1000));
      await _initializeDefaultCategories();
      setState(() {});
      _refreshController.refreshCompleted();
    } catch (e) {
      _refreshController.refreshFailed();
      _showErrorSnackBar('Failed to refresh: ${e.toString()}');
    }
  }

  // 🆕 NEW: Search functionality
  void _filterCakes(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _isSearching = _searchQuery.isNotEmpty;
      if (_isSearching) {
        _filteredCakes = _catalogue.where((cake) {
          return cake.name.toLowerCase().contains(_searchQuery) ||
                 cake.category.toLowerCase().contains(_searchQuery) ||
                 cake.description.toLowerCase().contains(_searchQuery);
        }).toList();
      } else {
        _filteredCakes = _catalogue;
      }
    });
  }

  // 🆕 NEW: Error handler
  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: Colors.white,
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          ),
        ),
      );
    }
  }

  Future<void> _initializeDefaultCategories() async {
    try {
      final collectionRef = _db.collection('categories');
      final snapshot = await collectionRef.limit(1).get();
      
      if (snapshot.docs.isEmpty) {
        final defaultCategories = [
          {
            'name': 'Happy birthday',
            'image': 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636605/31a569038fa874432adfd6e051556312_xouahs.jpg'
          },
          {
            'name': 'wedding',
            'image': 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636912/c5f61539488340672aea413d9a350489_udjozc.jpg'
          },
          {
            'name': 'Annversary',
            'image': 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636894/95d04f2a2141e52469063a552de0a0e4_qql6do.jpg'
          },
          {
            'name': 'custom',
            'image': 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636570/e39766b681f900a0398bd5440a379d0e_faikus.jpg'
          },
        ];

        for (var cat in defaultCategories) {
          await collectionRef.add(cat);
        }
        debugPrint('✅ Categories initialized in Firestore!');
      }
    } catch (e) {
      debugPrint('❌ Error initializing categories: $e');
      _showErrorSnackBar('Failed to load categories');
    }
  }

  void _listenToMyOrderUpdates() {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('⚠️ No authenticated user found');
      return;
    }

    try {
      _db.collection('orders')
          .where('userId', isEqualTo: user.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isEmpty) {
          _isFirstLoad = false;
          return;
        }

        for (var doc in snapshot.docs) {
          final orderId = doc.id;
          final data = doc.data();
          final currentStatus = data['status'] ?? 'Pending';

          if (_isFirstLoad) {
            _previousOrderStatuses[orderId] = currentStatus;
            continue;
          }

          final oldStatus = _previousOrderStatuses[orderId];
          if (oldStatus != null && oldStatus != currentStatus) {
            _previousOrderStatuses[orderId] = currentStatus;
            debugPrint("📦 Order $orderId: $oldStatus → $currentStatus");
          } else {
            _previousOrderStatuses[orderId] = currentStatus;
          }
        }

        _isFirstLoad = false;
      }, onError: (e) {
        debugPrint('❌ Error listening to orders: $e');
        _showErrorSnackBar('Failed to load orders');
      });
    } catch (e) {
      debugPrint('❌ Error setting up order listener: $e');
    }
  }

  String _formatPrice(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $formatted';
  }

  static const List<CakeItem> _catalogue = [
    CakeItem(
      name: 'Chocolate Cake',   
      price: 25000, 
      originalPrice: 35000, 
      imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=400', 
      category: 'Chocolate', 
      description: 'Rich and moist chocolate cake with chocolate cream and fresh chocolate flakes.', 
      rating: 4.8, 
      reviewCount: 120
    ),
    CakeItem(
      name: 'red velvet Cake',  
      price: 40000, 
      originalPrice: 38000, 
      imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636579/163e2ecf77d82f71430361fd1a3c2ad2_nr5psz.jpg', 
      category: 'Custom',    
      description: 'Classic red velvet with cream cheese frosting and a velvety smooth texture.', 
      rating: 4.7, 
      reviewCount: 98
    ),
    CakeItem(
      name: 'Vanilla Dream',    
      price: 30000, 
      originalPrice: 30000, 
      imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636570/ecdbcf797a2d5c26ea44d44eeb7f168a_nztxhz.jpg', 
      category: 'Vanilla',   
      description: 'Light and fluffy vanilla sponge with silky buttercream frosting.', 
      rating: 4.5, 
      reviewCount: 75
    ),
    CakeItem(
      name: 'Strawberry Bliss', 
      price: 30000, 
      originalPrice: 40000, 
      imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1777636590/3030c64942a6ba7877fc507b4f2acb90_jbagea.jpg', 
      category: 'Fruit',       
      description: 'Fresh strawberry layers with whipped cream and ripe strawberries.', 
      rating: 4.9, 
      reviewCount: 143
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHome(),
            const AllCakesScreen(),
            const CartScreen(),
            const OrdersScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHome() {
    return SmartRefresher(
      controller: _refreshController,
      onRefresh: _onRefresh,
      header: const WaterDropHeader(
        waterDropColor: _pink,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 22),
            
            // Show search results or normal home
            if (_isSearching) ...[
              const SizedBox(height: 16),
              _buildSearchResults(),
            ] else ...[
              _buildHeroBanner(),
              const SizedBox(height: 20),
              _buildMilestonesBanner(), 
              const SizedBox(height: 28),
              _sectionHeader('Categories', onSeeAll: () {}),
              const SizedBox(height: 14),
              _buildCategories(), 
              const SizedBox(height: 28),
              _sectionHeader('Popular Cakes',
                onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllCakesScreen()))),
              const SizedBox(height: 14),
              _buildPopularCakes(),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 🆕 NEW: Search results widget
  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Found ${_filteredCakes.length} cake${_filteredCakes.length == 1 ? '' : 's'}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        if (_filteredCakes.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Column(
                children: [
                  Icon(Icons.cake_outlined, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    'No cakes match "$_searchQuery"',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _filteredCakes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.77, // 🔥 FIXED: Kutoka 0.88 hadi 0.77 ili kadi irefuke chini na keki zifit vizuri
            ),
            itemBuilder: (_, i) => _cakeCard(_filteredCakes[i]),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Welcome back,', style: TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 2),
        Row(children: [
          Text(widget.userName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(width: 6),
          const Text('👑', style: TextStyle(fontSize: 22)),
        ]),
      ]),
      GestureDetector(
        onTap: () {
          setState(() => _selectedIndex = 3);
        },
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: const Icon(Icons.notifications_none_rounded, color: Colors.black87, size: 22),
        ),
      ),
    ]);
  }

  Widget _buildSearchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: TextField(
        onChanged: _filterCakes,
        decoration: InputDecoration(
          hintText: 'Search cakes, flavors...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade400, size: 22),
          suffixIcon: _isSearching
              ? GestureDetector(
                  onTap: () {
                    setState(() {
                      _searchQuery = '';
                      _filteredCakes = _catalogue;
                      _isSearching = false;
                    });
                  },
                  child: Icon(Icons.clear, color: Colors.grey.shade400, size: 20),
                )
              : Icon(Icons.tune, color: Colors.grey.shade400, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 160,
      decoration: BoxDecoration(color: const Color(0xFF2C1810), borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.hardEdge,
      child: Row(children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Delicious Cakes', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Baked with love', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => setState(() => _selectedIndex = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(color: _pink, borderRadius: BorderRadius.circular(20)),
                    child: const Text('Order Now', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(topRight: Radius.circular(22), bottomRight: Radius.circular(22)),
            child: CachedNetworkImage(
              imageUrl: 'https://res.cloudinary.com/dp5drxumj/image/upload/v1779538033/ChatGPT_Image_May_23_2026_02_04_22_PM_pmcjom.png',
              fit: BoxFit.cover,
              height: 160,
              placeholder: (context, url) => _buildImagePlaceholder(),
              errorWidget: (context, url, error) => Container(
                color: const Color(0xFF3D2015),
                child: const Icon(Icons.cake, size: 60, color: Colors.white30),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // 🆕 NEW: Image loading placeholder with shimmer
  Widget _buildImagePlaceholder() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(color: Colors.white),
    );
  }

  Widget _buildMilestonesBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MilestonesScreen()), 
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF758C), Color(0xFFFF7EB3)], 
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF758C).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Special Milestones & Dates 📅',
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Save your partner's birthday or anniversary and get 10% off!",
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
      GestureDetector(
        onTap: onSeeAll,
        child: const Text('See All', style: TextStyle(color: _pink, fontWeight: FontWeight.w600, fontSize: 14)),
      ),
    ]);
  }

  Widget _buildCategories() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db.collection('categories').orderBy('name').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildCategoryShimmer();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text('No categories available', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          );
        }

        final categoryDocs = snapshot.data!.docs;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal, 
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: categoryDocs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final name = data['name'] ?? 'Category';
              final imageUrl = data['image'] ?? ''; 

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AllCakesScreen(selectedCategory: name),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0), 
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE8E0), 
                          borderRadius: BorderRadius.circular(20), 
                        ),
                        clipBehavior: Clip.hardEdge, 
                        child: imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => _buildImagePlaceholder(),
                                errorWidget: (context, url, error) => 
                                  const Icon(Icons.cake_outlined, color: _pink, size: 28),
                              )
                            : const Icon(Icons.cake_outlined, color: _pink, size: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name, 
                        style: const TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // 🆕 NEW: Shimmer loading for categories
  Widget _buildCategoryShimmer() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(4, (index) {
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Column(
              children: [
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: 60,
                    height: 12,
                    color: Colors.grey[300],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPopularCakes() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredCakes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.77, // 🔥 FIXED: Kutoka 0.88 hadi 0.77 ili kuzuia picha na maandishi kubanana chini
      ),
      itemBuilder: (_, i) => _cakeCard(_filteredCakes[i]),
    );
  }

  Widget _cakeCard(CakeItem cake) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CakeDetailScreen(cake: cake))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: cake.imageUrl,
                  fit: BoxFit.cover, // 🔥 FIXED: Inajaza picha nzima eneo la juu bila kuacha mabaki meupe
                  placeholder: (context, url) => _buildImagePlaceholder(),
                  errorWidget: (context, url, error) => Container(
                    color: const Color(0xFFFDE8E0),
                    child: const Center(child: Icon(Icons.cake, size: 48, color: AppColors.primary)),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cake.name, 
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis, // Inazuia error ikitokea jina likawa refu mno
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(_formatPrice(cake.price), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _pink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    const labels = ['Home', 'Categories', 'Cart', 'Orders', 'Profile'];
    const icons  = [Icons.home_rounded, Icons.grid_view_rounded, Icons.shopping_cart_outlined, Icons.receipt_long_outlined, Icons.person_outline];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(5, (i) {
              final sel = _selectedIndex == i;
              final isCart = i == 2;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icons[i], color: sel ? _pink : Colors.grey.shade400, size: 26),
                        const SizedBox(height: 4),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                            color: sel ? _pink : Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                    if (isCart && _cart.itemCount > 0)
                      Positioned(
                        top: -6,
                        right: -6,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(color: _pink, shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              '${_cart.itemCount}',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}