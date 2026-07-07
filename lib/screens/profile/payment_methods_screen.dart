// ─────────────────────────────────────────────────────────────────────────────
// lib/screens/profile/payment_methods_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});
  static const _pink = Color(0xFFE8325A);

  CollectionReference _pmRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users').doc(uid).collection('paymentMethods');
  }

  void _showAddSheet(BuildContext context) {
    int selectedType = 0; // 0=Mobile, 1=Bank, 2=Card
    final nameCtrl   = TextEditingController();
    final numCtrl    = TextEditingController();
    final types      = ['Mobile Money', 'Bank Transfer', 'Card Payment'];
    final typeIcons  = [Icons.phone_android_rounded, Icons.account_balance_outlined, Icons.credit_card_rounded];

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Ongeza Njia ya Malipo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            // Type selector
            Row(children: List.generate(3, (i) => Expanded(child: Padding(
              padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
              child: GestureDetector(
                onTap: () => setS(() => selectedType = i),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selectedType == i ? const Color(0xFFFFEBEF) : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: selectedType == i ? _pink : Colors.grey.shade200,
                      width: selectedType == i ? 2 : 1)),
                  child: Column(children: [
                    Icon(typeIcons[i], color: selectedType == i ? _pink : Colors.grey, size: 20),
                    const SizedBox(height: 4),
                    Text(types[i].split(' ').first, style: TextStyle(fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: selectedType == i ? _pink : Colors.grey)),
                  ]))))))),
            const SizedBox(height: 16),
            _field(nameCtrl, selectedType == 0 ? 'Jina (M-Pesa, Tigo Pesa...)' :
              selectedType == 1 ? 'Jina la Benki' : 'Mwenyewe wa Kadi', Icons.person_outline),
            const SizedBox(height: 12),
            _field(numCtrl,  selectedType == 0 ? 'Nambari ya Simu' :
              selectedType == 1 ? 'Nambari ya Akaunti' : 'Nambari ya Kadi', Icons.numbers_outlined,
              type: TextInputType.number),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await _pmRef().add({
                    'type':   types[selectedType],
                    'name':   nameCtrl.text.trim(),
                    'number': numCtrl.text.trim(),
                    'addedAt': FieldValue.serverTimestamp(),
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Hifadhi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))),
          ]))));
  }

  static Widget _field(TextEditingController c, String hint, IconData icon,
      {TextInputType type = TextInputType.text}) {
    return TextField(controller: c, keyboardType: type,
      decoration: InputDecoration(hintText: hint,
        prefixIcon: Icon(icon, color: _pink, size: 20),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _pink, width: 1.5))));
  }

  IconData _typeIcon(String type) {
    if (type.contains('Mobile')) return Icons.phone_android_rounded;
    if (type.contains('Bank'))   return Icons.account_balance_outlined;
    return Icons.credit_card_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Payment Methods',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline, color: _pink, size: 26),
            onPressed: () => _showAddSheet(context)),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: StreamBuilder<QuerySnapshot>(
        stream: _pmRef().orderBy('addedAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _pink));
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.credit_card_outlined, size: 72, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text('Huna njia za malipo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Bonyeza + kuongeza njia ya malipo', style: TextStyle(color: Colors.grey.shade500)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                onPressed: () => _showAddSheet(context),
                icon: const Icon(Icons.add), label: const Text('Ongeza Njia')),
            ]));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snap.data!.docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final doc = snap.data!.docs[i];
              final d   = doc.data() as Map<String, dynamic>;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))]),
                child: Row(children: [
                  Container(width: 44, height: 44,
                    decoration: BoxDecoration(color: const Color(0xFFFFEBEF), shape: BoxShape.circle),
                    child: Icon(_typeIcon(d['type'] ?? ''), color: _pink, size: 22)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(d['number'] ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                    Text(d['type'] ?? '', style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                  ])),
                  IconButton(icon: Icon(Icons.delete_outline, color: Colors.grey.shade400),
                    onPressed: () => _pmRef().doc(doc.id).delete()),
                ]));
            });
        }),
    );
  }
}