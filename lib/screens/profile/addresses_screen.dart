// lib/screens/profile/addresses_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});
  static const _pink = Color(0xFFE8325A);

  CollectionReference _addressRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users').doc(uid).collection('addresses');
  }

  void _showAddressSheet(BuildContext context, {DocumentSnapshot? doc}) {
    final streetCtrl  = TextEditingController(text: doc?['street']   ?? '');
    final cityCtrl    = TextEditingController(text: doc?['city']     ?? '');
    final regionCtrl  = TextEditingController(text: doc?['region']   ?? '');
    final labelCtrl   = TextEditingController(text: doc?['label']    ?? '');
    bool isDefault    = doc?['isDefault'] ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Text(doc == null ? 'Ongeza Anwani' : 'Hariri Anwani',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _field(labelCtrl,  'Lebo (Nyumbani, Kazi...)', Icons.bookmark_outline),
            const SizedBox(height: 12),
            _field(streetCtrl, 'Mtaa / Barabara',          Icons.location_on_outlined),
            const SizedBox(height: 12),
            _field(cityCtrl,   'Mji',                       Icons.location_city_outlined),
            const SizedBox(height: 12),
            _field(regionCtrl, 'Mkoa',                      Icons.map_outlined),
            const SizedBox(height: 12),
            Row(children: [
              Switch(value: isDefault, activeColor: _pink,
                onChanged: (v) => setS(() => isDefault = v)),
              const SizedBox(width: 8),
              const Text('Weka kama anwani kuu', style: TextStyle(fontSize: 14)),
            ]),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
                onPressed: () async {
                  if (streetCtrl.text.trim().isEmpty || cityCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Jaza angalau Mtaa na Mji')));
                    return;
                  }
                  final data = {
                    'label':     labelCtrl.text.trim().isEmpty ? 'Nyumbani' : labelCtrl.text.trim(),
                    'street':    streetCtrl.text.trim(),
                    'city':      cityCtrl.text.trim(),
                    'region':    regionCtrl.text.trim(),
                    'isDefault': isDefault,
                  };
                  if (doc == null) {
                    await _addressRef().add(data);
                  } else {
                    await _addressRef().doc(doc.id).update(data);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Hifadhi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))),
          ]))));
  }

  static Widget _field(TextEditingController ctrl, String hint, IconData icon) {
    return TextField(controller: ctrl,
      decoration: InputDecoration(hintText: hint,
        prefixIcon: Icon(icon, color: _pink, size: 20),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _pink, width: 1.5))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Addresses',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline, color: _pink, size: 26),
            onPressed: () => _showAddressSheet(context)),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: StreamBuilder<QuerySnapshot>(
        stream: _addressRef().snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _pink));
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.location_off_outlined, size: 72, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text('Huna anwani zilizohifadhiwa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Bonyeza + kuongeza anwani mpya',
                style: TextStyle(color: Colors.grey.shade500)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: _pink, foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                onPressed: () => _showAddressSheet(context),
                icon: const Icon(Icons.add), label: const Text('Ongeza Anwani')),
            ]));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snap.data!.docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final doc  = snap.data!.docs[i];
              final d    = doc.data() as Map<String, dynamic>;
              final isDef = d['isDefault'] ?? false;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDef ? _pink : Colors.transparent, width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                    blurRadius: 10, offset: const Offset(0, 3))]),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: isDef ? const Color(0xFFFFEBEF) : const Color(0xFFF0F0F0),
                      shape: BoxShape.circle),
                    child: Icon(Icons.location_on_rounded,
                      color: isDef ? _pink : Colors.grey, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(d['label'] ?? 'Nyumbani',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      if (isDef) ...[
                        const SizedBox(width: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFFFEBEF),
                            borderRadius: BorderRadius.circular(10)),
                          child: const Text('Kuu', style: TextStyle(fontSize: 10,
                            fontWeight: FontWeight.bold, color: _pink))),
                      ],
                    ]),
                    const SizedBox(height: 4),
                    Text('${d['street'] ?? ''}, ${d['city'] ?? ''}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    if ((d['region'] ?? '').toString().isNotEmpty)
                      Text(d['region'], style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                  ])),
                  PopupMenuButton<String>(
                    onSelected: (val) async {
                      if (val == 'edit') _showAddressSheet(context, doc: doc);
                      if (val == 'delete') {
                        await _addressRef().doc(doc.id).delete();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit',   child: Text('Hariri')),
                      PopupMenuItem(value: 'delete', child: Text('Futa',
                        style: TextStyle(color: Colors.red))),
                    ],
                    child: Icon(Icons.more_vert, color: Colors.grey.shade400)),
                ]));
            });
        }),
    );
  }
}