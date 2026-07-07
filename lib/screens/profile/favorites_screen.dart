// lib/screens/profile/favorites_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/cake_model.dart';
import '../cakes/cake_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  static const _pink = Color(0xFFE8325A);

  String tsh(double v) {
    final f = v.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $f';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('My Favorites',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: uid == null
          ? const Center(child: Text('Tafadhali ingia kwanza'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users').doc(uid).collection('favorites')
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _pink));
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.favorite_outline, size: 72, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('Huna vipendwa bado',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Bonyeza ❤️ kwenye keki unayopenda',
                      style: TextStyle(color: Colors.grey.shade500)),
                  ]));
                }

                final docs = snap.data!.docs;
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14, 
                    childAspectRatio: 0.82),
                  itemBuilder: (context, i) {
                    final d = docs[i].data() as Map<String, dynamic>;
                    final cake = CakeItem(
                      name:          d['name']          ?? 'Keki',
                      price:         (d['price']         ?? 0).toDouble(),
                      originalPrice: (d['originalPrice'] ?? 0).toDouble(),
                      imageUrl:      d['imageUrl']       ?? '',
                      category:      d['category']       ?? '',
                      description:   d['description']    ?? '',
                      rating:        (d['rating']        ?? 5.0).toDouble(),
                      reviewCount:   d['reviewCount']    ?? 0,
                    );

                    return GestureDetector(
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => CakeDetailScreen(cake: cake))),
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
                            blurRadius: 12, offset: const Offset(0, 4))]),
                        clipBehavior: Clip.hardEdge,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: Stack(fit: StackFit.expand, children: [
                            Image.network(cake.imageUrl, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFFFDE8E0),
                                child: const Center(child: Icon(Icons.cake, size: 48, color: _pink)))),
                            Positioned(top: 8, right: 8,
                              child: GestureDetector(
                                onTap: () => FirebaseFirestore.instance
                                    .collection('users').doc(uid)
                                    .collection('favorites').doc(docs[i].id).delete(),
                                child: Container(width: 30, height: 30,
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  child: const Icon(Icons.favorite_rounded, color: _pink, size: 16)))),
                          ])),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(cake.name, style: const TextStyle(fontSize: 13,
                                fontWeight: FontWeight.bold, color: Colors.black87),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text(tsh(cake.price), style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700, color: _pink)),
                            ])),
                        ])));
                  },
                ); // <── Mabano yote ya GridView.builder yamefungwa vizuri hapa
              },
            ), // <── Mabano ya StreamBuilder yamefungwa hapa
    );
  }
}