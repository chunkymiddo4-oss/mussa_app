// lib/screens/profile/my_orders_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  static const _pink = Color(0xFFE8325A);

  String tsh(double v) {
    final f = v.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return 'Tsh $f';
  }

  // ILEREKEBISHWA ILI IFANANE NA STATUS ZAKO HALISI
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return Colors.green;
      case 'canceled': return Colors.red;
      case 'processing': return Colors.blue;
      case 'pending': return Colors.orange; // Inalingana na 'Pending'
      default: return Colors.orange;
    }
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
        title: const Text('Maagizo Yangu', // Imetafsiriwa kuwa ya kiswahili kidogo
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: uid == null
          ? const Center(child: Text('Tafadhali ingia kwanza'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('userId', isEqualTo: uid)
                  // Hapa pia itahitaji index kama itagoma, unaweza kutoa orderBy kwa muda kama isipoleta data
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Kuna tatizo la Index au mtandao: ${snap.error}', textAlign: TextAlign.center),
                  ));
                }

                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _pink));
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.receipt_long_outlined, size: 72, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('Huna maagizo bado',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 8),
                    Text('Agiza keki yako ya kwanza leo!',
                      style: TextStyle(color: Colors.grey.shade500)),
                  ]));
                }

                final orders = snap.data!.docs;
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final d      = orders[i].data() as Map<String, dynamic>;
                    
                    // ZILEREKEBISHWA KUFANANA NA DATA HALISI YA FIRESTORE
                    final status = d['status'] ?? 'Pending';
                    final items  = d['item_count'] ?? 1; // Kutoka itemCount kwenda item_count
                    final total  = (d['total_amount'] ?? 0).toDouble(); // Kutoka total kwenda total_amount
                    final orderNo = d['order_number'] ?? '#MUSSA${orders[i].id.substring(0, 5).toUpperCase()}';
                    
                    final date   = d['createdAt'] != null
                        ? (d['createdAt'] as Timestamp).toDate()
                        : DateTime.now();

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                          blurRadius: 10, offset: const Offset(0, 3))]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(orderNo,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(status).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20)),
                            child: Text(status,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                                color: _statusColor(status)))),
                        ]),
                        const SizedBox(height: 10),
                        Divider(color: Colors.grey.shade100),
                        const SizedBox(height: 8),
                        Row(children: [
                          Icon(Icons.shopping_bag_outlined, size: 16, color: Colors.grey.shade400),
                          const SizedBox(width: 6),
                          Text('$items keki',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          const Spacer(),
                          Text(tsh(total),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: _pink)),
                        ]),
                        const SizedBox(height: 6),
                        Row(children: [
                          Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey.shade400),
                          const SizedBox(width: 6),
                          Text('${date.day}/${date.month}/${date.year}',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        ]),
                      ]));
                  });
              }));
  }
}