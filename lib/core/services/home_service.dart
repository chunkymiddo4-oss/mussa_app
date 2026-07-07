// lib/services/home_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/cake_model.dart';

/// Home Service handles all business logic for the home screen
/// This separates concerns and makes testing easier
class HomeService {
  static final HomeService _instance = HomeService._internal();

  factory HomeService() => _instance;

  HomeService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Initialize default categories in Firestore if they don't exist
  Future<void> initializeDefaultCategories() async {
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
            'name': 'Anniversary',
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
      rethrow;
    }
  }

  /// Get stream of categories from Firestore
  Stream<QuerySnapshot> getCategoriesStream() {
    try {
      return _db.collection('categories').orderBy('name').snapshots();
    } catch (e) {
      debugPrint('❌ Error getting categories stream: $e');
      rethrow;
    }
  }

  /// Listen to order updates for current user
  Stream<QuerySnapshot> getOrderUpdatesStream() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found');
    }

    return _db.collection('orders')
        .where('userId', isEqualTo: user.uid)
        .snapshots();
  }

  /// Search cakes from local list
  /// In a real app, this would search from Firestore
  List<CakeItem> searchCakes(
    String query,
    List<CakeItem> catalogue,
  ) {
    if (query.isEmpty) return catalogue;

    final lowerQuery = query.toLowerCase();
    return catalogue.where((cake) {
      return cake.name.toLowerCase().contains(lowerQuery) ||
             cake.category.toLowerCase().contains(lowerQuery) ||
             cake.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Format price with currency
  String formatPrice(double amount) {
    final formatted = amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $formatted';
  }

  /// Get current user
  User? getCurrentUser() => _auth.currentUser;

  /// Refresh categories
  Future<void> refreshCategories() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 1000));
      await initializeDefaultCategories();
    } catch (e) {
      debugPrint('❌ Error refreshing categories: $e');
      rethrow;
    }
  }
}