// lib/screens/orders/orders_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cached_network_image/cached_network_image.dart'; 
import 'order_tracking_screen.dart'; 

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  static const _pinkAccent = Color(0xFFE8325A);
  static const _purpleGradient = Color(0xFF9C27B0);
  static const _backgroundColor = Color(0xFFFAF5F2); 
  static const _surfaceColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatTsh(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return 'Tsh $formatted';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending': return const Color(0xFFFF9800); 
      case 'completed': return const Color(0xFF10B981); 
      case 'canceled': return const Color(0xFFEF4444); 
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, 
      appBar: AppBar(
        backgroundColor: _surfaceColor,
        elevation: 0,
        automaticallyImplyLeading: false, 
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'Oda Zangu', 
            style: TextStyle(
              color: Color(0xFF1A1A1A),
              fontWeight: FontWeight.w900,
              fontSize: 24, 
              letterSpacing: -0.5,
            ),
          ),
        ),
        centerTitle: false, 
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: _pinkAccent,
                unselectedLabelColor: Colors.grey.shade400,
                indicatorColor: _pinkAccent,
                indicatorWeight: 3.5,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: Colors.transparent,
                labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.2),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                tabs: const [
                  Tab(text: 'Zinazosubiri'),
                  Tab(text: 'Zilizokamilika'),
                  Tab(text: 'Zilizofutwa'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList('Pending'),
          _buildOrderList('Completed'),
          _buildOrderList('Canceled'),
        ],
      ),
    );
  }

  Widget _buildOrderList(String status) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (!authSnapshot.hasData || authSnapshot.data == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded, size: 60, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                const Text(
                  'Tafadhali ingia kwenye akaunti kuona oda zako',
                  style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }

        final User user = authSnapshot.data!;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .where('userId', isEqualTo: user.uid) 
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text('Kuna tatizo la mtandao au Firebase setup yako.', textAlign: TextAlign.center),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: 3,
                itemBuilder: (_, __) => _buildSkeletonLoader(),
              );
            }

            final allDocs = snapshot.data?.docs ?? [];

            final docs = allDocs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final dbStatus = (data['status'] ?? '').toString().toLowerCase().trim();
              final targetStatus = status.toLowerCase().trim();
              return dbStatus == targetStatus;
            }).toList();

            if (docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(Icons.shopping_bag_outlined, size: 48, color: Colors.grey.shade400),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Hujafanya oda yoyote bado',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Oda zako za keki zitaonekana hapa.',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data() as Map<String, dynamic>;

                final rawAmount = data['total_amount'];
                double totalAmount = 0.0;
                if (rawAmount is num) {
                  totalAmount = rawAmount.toDouble();
                } else if (rawAmount is String) {
                  totalAmount = double.tryParse(rawAmount) ?? 0.0;
                }

                final rawCount = data['item_count'];
                int itemCount = 1;
                if (rawCount is num) {
                  itemCount = rawCount.toInt();
                } else if (rawCount is String) {
                  itemCount = int.tryParse(rawCount) ?? 1;
                }

                final orderNumber = data['order_number'] ?? '#MS-${doc.id.substring(0, 5).toUpperCase()}';
                final paymentMethod = data['payment_method'] ?? 'COD';

                // ── MAPINDUZI YA KOSA: KUVUTA PICHA KUTOKA NDANI YA ITEMS ──
                final itemsList = data['items'] as List? ?? [];
                String imageUrl = '';
                
                if (itemsList.isNotEmpty) {
                  final firstItem = itemsList[0] as Map? ?? {};
                  // Inasoma uwanja wako wa 'cake_image_url' uliopo ndani ya item ya kwanza
                  imageUrl = (firstItem['cake_image_url'] ?? firstItem['image'] ?? '').toString();
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4A1521).withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                                ]
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: imageUrl.isNotEmpty 
                                  ? CachedNetworkImage(
                                      imageUrl: imageUrl, 
                                      width: 80, 
                                      height: 80, 
                                      fit: BoxFit.cover,
                                      placeholder: (ctx, url) => _buildImagePlaceholder(),
                                      errorWidget: (ctx, err, stack) => _buildFallbackImage(),
                                    )
                                  : _buildFallbackImage(),
                              ),
                            ),
                            const SizedBox(width: 14),
                            
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          orderNumber,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.black87),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(status).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(100),
                                        ),
                                        child: Text(
                                          status == 'Pending' ? 'INASUBIRI' : (status == 'Completed' ? 'IMEKAMILIKA' : 'ILIFUTWA'),
                                          style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.3),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Idadi: $itemCount Keki • $paymentMethod',
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatTsh(totalAmount),
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF111111)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      if (status.toLowerCase().trim() == 'pending') ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: List.generate(30, (i) => Expanded(
                              child: Container(
                                color: i % 2 == 0 ? Colors.transparent : Colors.grey.shade200,
                                height: 1.5,
                              ),
                            )),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                          child: Container(
                            width: double.infinity,
                            height: 46,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [_pinkAccent, _purpleGradient],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: _pinkAccent.withOpacity(0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.delivery_dining_rounded, color: Colors.white, size: 20), 
                              label: const Text(
                                'Fuatilia Oda yako hapa', 
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.3),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderTrackingScreen(orderId: doc.id),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      width: 80, height: 80, 
      color: const Color(0xFFFFEBEF),
      child: const Icon(Icons.cake_rounded, color: _pinkAccent, size: 30),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: 80, height: 80,
      color: Colors.grey.shade100,
      child: Center(child: Icon(Icons.image, color: Colors.grey.shade300, size: 24)),
    );
  }

  Widget _buildSkeletonLoader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      height: 112,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(16)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 100, height: 14, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(width: 140, height: 12, decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 10),
                Container(width: 70, height: 16, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4))),
              ],
            ),
          )
        ],
      ),
    );
  }
}