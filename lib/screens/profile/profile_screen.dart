// lib/screens/profile/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../firebase/auth_service.dart';
import '../auth/login_screen.dart';
import 'my_orders_screen.dart';
import 'addresses_screen.dart';
import 'payment_methods_screen.dart';
import 'favorites_screen.dart';
import 'profile_sub_screens.dart'; // notifications, settings, help, about

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _pink = Color(0xFFE8325A);

  // ── Each menu item now has a destination ──────────────────────
  late final List<_MenuItem> _menuItems = [
    _MenuItem(
      icon: Icons.receipt_long_outlined,
      label: 'My Orders',
      onTap: () => _go(const MyOrdersScreen()),
    ),
    _MenuItem(
      icon: Icons.location_on_outlined,
      label: 'Addresses',
      onTap: () => _go(const AddressesScreen()),
    ),
    _MenuItem(
      icon: Icons.credit_card_outlined,
      label: 'Payment Methods',
      onTap: () => _go(const PaymentMethodsScreen()),
    ),
    _MenuItem(
      icon: Icons.favorite_outline,
      label: 'My Favorites',
      onTap: () => _go(const FavoritesScreen()),
    ),
    _MenuItem(
      icon: Icons.notifications_outlined,
      label: 'Notifications',
      onTap: () => _go(const NotificationsScreen()),
    ),
    _MenuItem(
      icon: Icons.settings_outlined,
      label: 'Settings',
      onTap: () => _go(const SettingsScreen()),
    ),
    _MenuItem(
      icon: Icons.help_outline,
      label: 'Help & Support',
      onTap: () => _go(const HelpSupportScreen()),
    ),
    _MenuItem(
      icon: Icons.info_outline,
      label: 'About Mussa Cake',
      onTap: () => _go(const AboutScreen()),
    ),
  ];

  void _go(Widget screen) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => screen));

  // ── Logout ─────────────────────────────────────────────────────
  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Toka', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Je, unataka kutoka?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hapana', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _pink, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService().logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
            },
            child: const Text('Ndio, Toka')),
        ]));
  }

  // ── Edit profile sheet ─────────────────────────────────────────
  void _showEditProfile(String currentName, String currentPhone) {
    final nameCtrl  = TextEditingController(text: currentName);
    final phoneCtrl = TextEditingController(text: currentPhone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Hariri Wasifu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _sheetField(ctrl: nameCtrl,  hint: 'Jina Kamili',      icon: Icons.person_outline),
          const SizedBox(height: 14),
          _sheetField(ctrl: phoneCtrl, hint: 'Nambari ya Simu',  icon: Icons.phone_outlined,
            type: TextInputType.phone),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _pink, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))),
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  await FirebaseFirestore.instance
                      .collection('users').doc(user.uid)
                      .update({
                    'fullName': nameCtrl.text.trim(),
                    'phone':    phoneCtrl.text.trim(),
                  });
                }
                if (mounted) Navigator.pop(ctx);
              },
              child: const Text('Hifadhi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))),
        ])));
  }

  Widget _sheetField({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(controller: ctrl, keyboardType: type,
      decoration: InputDecoration(hintText: hint,
        prefixIcon: Icon(icon, color: _pink, size: 20),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _pink, width: 1.5))));
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator(color: _pink));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users').doc(currentUser.uid).snapshots(),
      builder: (context, snapshot) {
        final data = (snapshot.hasData && snapshot.data!.exists)
            ? snapshot.data!.data() as Map<String, dynamic>
            : <String, dynamic>{};

        final String fullName = data['fullName'] ?? 'Mtumiaji';
        final String phone    = data['phone']    ?? '';
        final String email    = data['email']    ?? currentUser.email ?? '';
        final String role     = data['role']     ?? 'user';

        return Scaffold(
          backgroundColor: const Color(0xFFFAF5F0),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // ── Title ──────────────────────────────────────
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Text('Profile',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                      color: Colors.black87))),

                const SizedBox(height: 20),

                // ── Profile card ───────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10, offset: const Offset(0, 3))]),
                    child: Row(children: [
                      // Avatar
                      Container(width: 64, height: 64,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          color: const Color(0xFFFDE8E0),
                          border: Border.all(color: _pink.withOpacity(0.3), width: 2)),
                        child: ClipOval(child: Icon(Icons.person, size: 38, color: _pink))),
                      const SizedBox(width: 16),
                      // Info
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(fullName,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                              color: Colors.black87),
                            maxLines: 1, overflow: TextOverflow.ellipsis)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: role == 'admin'
                                  ? const Color(0xFFFFEBEF)
                                  : const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(10)),
                            child: Text(role == 'admin' ? '👑 Admin' : '👤 User',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold,
                                color: role == 'admin' ? _pink : Colors.green))),
                        ]),
                        const SizedBox(height: 4),
                        if (phone.isNotEmpty) Row(children: [
                          Icon(Icons.phone, size: 13, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Text(phone, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                        ]),
                        if (email.isNotEmpty) Row(children: [
                          Icon(Icons.email_outlined, size: 13, color: Colors.grey.shade400),
                          const SizedBox(width: 4),
                          Expanded(child: Text(email,
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                            maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ]),
                      ])),
                      // Edit
                      GestureDetector(
                        onTap: () => _showEditProfile(fullName, phone),
                        child: Container(width: 36, height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFEBEF), shape: BoxShape.circle),
                          child: const Icon(Icons.edit_outlined, size: 18, color: _pink))),
                    ]))),

                const SizedBox(height: 20),

                // ── Menu list ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10, offset: const Offset(0, 3))]),
                    child: Column(
                      children: List.generate(_menuItems.length, (i) {
                        final isLast = i == _menuItems.length - 1;
                        return Column(children: [
                          _menuTile(_menuItems[i]),
                          if (!isLast) Divider(height: 1, indent: 56,
                            endIndent: 16, color: Colors.grey.shade100),
                        ]);
                      })))),

                const SizedBox(height: 24),

                // ── Logout ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(width: double.infinity, height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _pink,
                        side: const BorderSide(color: Color(0xFFFFD5DC), width: 1.5),
                        backgroundColor: const Color(0xFFFFF0F3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26))),
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: const Text('Logout',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))))),

                const SizedBox(height: 30),
              ]))));
      });
  }

  Widget _menuTile(_MenuItem item) {
    return GestureDetector(
      onTap: item.onTap, // ✅ Now navigates to the real screen
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(width: 38, height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5F0),
              borderRadius: BorderRadius.circular(10)),
            child: Icon(item.icon, color: Colors.black87, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Text(item.label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500,
              color: Colors.black87))),
          Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
        ])));
  }
}

class _MenuItem {
  final IconData     icon;
  final String       label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});
}