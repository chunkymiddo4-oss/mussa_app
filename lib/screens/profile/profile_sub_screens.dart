// lib/screens/profile/notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _pink = Color(0xFFE8325A);

  bool _orderUpdates  = true;
  bool _promotions     = true;
  bool _deliveryAlerts = true;
  bool _newCakes       = false;
  bool _appUpdates     = false;
  bool _isLoading     = true;

  @override
  void initState() { super.initState(); _loadPrefs(); }

  Future<void> _loadPrefs() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) { setState(() => _isLoading = false); return; }
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('settings').doc('notifications').get();
    if (doc.exists && mounted) {
      final d = doc.data()!;
      setState(() {
        _orderUpdates   = d['orderUpdates']   ?? true;
        _promotions     = d['promotions']     ?? true;
        _deliveryAlerts = d['deliveryAlerts'] ?? true;
        _newCakes       = d['newCakes']       ?? false;
        _appUpdates     = d['appUpdates']     ?? false;
        _isLoading      = false;
      });
    } else { setState(() => _isLoading = false); }
  }

  Future<void> _savePrefs() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('users').doc(uid)
        .collection('settings').doc('notifications').set({
      'orderUpdates':   _orderUpdates,
      'promotions':     _promotions,
      'deliveryAlerts': _deliveryAlerts,
      'newCakes':       _newCakes,
      'appUpdates':     _appUpdates,
    });
  }

  Widget _tile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        ])),
        Switch(value: value, activeColor: _pink,
          onChanged: (v) { onChanged(v); _savePrefs(); }),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Notifications', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _pink))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(bottom: 12, left: 4),
                  child: Text('Arifa za Maagizo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
                _tile('Masasisho ya Agizo',  'Jua wakati agizo lako linabadilika',   _orderUpdates,   (v) => setState(() => _orderUpdates   = v)),
                _tile('Tahadhari za Usafiri', 'Pokea arifa za usafiri wa keki',       _deliveryAlerts, (v) => setState(() => _deliveryAlerts = v)),
                const Padding(padding: EdgeInsets.only(bottom: 12, top: 8, left: 4),
                  child: Text('Matangazo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
                _tile('Punguzo na Ofa',  'Pokea ofa maalum na punguzo',     _promotions, (v) => setState(() => _promotions = v)),
                _tile('Keki Mpya',       'Jua keki mpya zinapopatikana',    _newCakes,   (v) => setState(() => _newCakes   = v)),
                const Padding(padding: EdgeInsets.only(bottom: 12, top: 8, left: 4),
                  child: Text('Programu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
                _tile('Masasisho ya Programu', 'Pokea arifa za toleo jipya', _appUpdates, (v) => setState(() => _appUpdates = v)),
              ])));
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// lib/screens/profile/settings_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _pink = Color(0xFFE8325A);
  bool _darkMode     = false;
  String _language   = 'Kiswahili';
  final _langs       = ['Kiswahili', 'English'];

  Widget _card({required Widget child}) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
    child: child);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Settings', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          const Padding(padding: EdgeInsets.only(bottom: 12, left: 4),
            child: Text('Muonekano', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
          _card(child: Row(children: [
            const Icon(Icons.dark_mode_outlined, size: 22),
            const SizedBox(width: 14),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hali ya Giza', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              Text('Badilisha mandhari ya programu', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ])),
            Switch(value: _darkMode, activeColor: _pink,
              onChanged: (v) { setState(() => _darkMode = v);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Hali ya giza itapatikana hivi karibuni')));
              }),
          ])),

          const Padding(padding: EdgeInsets.only(bottom: 12, left: 4),
            child: Text('Lugha', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
          _card(child: Row(children: [
            const Icon(Icons.language_outlined, size: 22),
            const SizedBox(width: 14),
            const Expanded(child: Text('Lugha ya Programu',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
            DropdownButton<String>(
              value: _language, underline: const SizedBox(),
              items: _langs.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
              onChanged: (v) => setState(() => _language = v!)),
          ])),

          const Padding(padding: EdgeInsets.only(bottom: 12, left: 4),
            child: Text('Akaunti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey))),
          _card(child: GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Badilisha nywila inakuja hivi karibuni'))),
            child: const Row(children: [
              Icon(Icons.lock_outline, size: 22),
              SizedBox(width: 14),
              Expanded(child: Text('Badilisha Nywila',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
              Icon(Icons.chevron_right, color: Colors.grey),
            ]))),

          _card(child: GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Futa akaunti inakuja hivi karibuni'))),
            child: const Row(children: [
              Icon(Icons.delete_outline, size: 22, color: Colors.red),
              SizedBox(width: 14),
              Expanded(child: Text('Futa Akaunti',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.red))),
              Icon(Icons.chevron_right, color: Colors.grey),
            ]))),
        ])));
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// lib/screens/profile/help_support_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  static const _pink = Color(0xFFE8325A);
  int? _openIndex;

  final _faqs = const [
    _FAQ('Ninawezaje kufuatilia agizo langu?',
      'Nenda kwenye ukurasa wa "My Orders" katika sehemu ya Wasifu. Hapo utaona hali ya maagizo yako yote ya sasa na yaliyopita.'),
    _FAQ('Ninawezaje kubadilisha anwani ya uwasilishaji?',
      'Nenda kwenye "Addresses" katika Wasifu, kisha hariri au ongeza anwani mpya kabla ya kulipa.'),
    _FAQ('Keki inachukua muda gani kuwasilishwa?',
      'Kawaida uwasilishaji huchukua saa 1-3 ndani ya Dar es Salaam. Maeneo mengine yanaweza kuchukua muda zaidi.'),
    _FAQ('Ninawezaje kuomba keki maalum?',
      'Bonyeza "Maalum" katika aina za keki, au wasiliana nasi moja kwa moja kupitia WhatsApp au simu.'),
    _FAQ('Je, ninaweza kurudisha agizo?',
      'Tunakubali marudisho ndani ya masaa 24 baada ya kupokea agizo, ikiwa kuna tatizo na ubora wa keki. Wasiliana nasi haraka iwezekanavyo.'),
    _FAQ('Ninapomaliza kununua, ninaweza kubadilisha maagizo yangu?',
      'Maagizo yanaweza kubadilishwa ndani ya dakika 15 baada ya kutumia. Baada ya hapo, maagizo ya tayari yanaanza kutengenezwa.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Help & Support', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Contact cards
          Row(children: [
            Expanded(child: _contactCard(Icons.phone_outlined,   '+255 781357937', 'Piga Simu', Colors.green)),
            const SizedBox(width: 12),
            Expanded(child: _contactCard(Icons.chat_outlined,    'WhatsApp',         'Andika',   const Color(0xFF25D366))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _contactCard(Icons.email_outlined,   'info@mussacake.co.tz', 'chunkymiddo4@gmail.com', Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: _contactCard(Icons.location_on_outlined, 'Dar es Salaam', 'Duka Letu', _pink)),
          ]),

          const SizedBox(height: 24),
          const Text('Maswali Yanayoulizwa Mara kwa Mara',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 12),

          // FAQ accordion
          ...List.generate(_faqs.length, (i) {
            final open = _openIndex == i;
            return GestureDetector(
              onTap: () => setState(() => _openIndex = open ? null : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: open ? _pink.withOpacity(0.3) : Colors.transparent),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(_faqs[i].question,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14,
                        color: open ? _pink : Colors.black87))),
                    Icon(open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: open ? _pink : Colors.grey.shade400),
                  ]),
                  if (open) ...[
                    const SizedBox(height: 10),
                    Text(_faqs[i].answer,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.6)),
                  ],
                ])));
          }),

          const SizedBox(height: 16),
        ])));
  }

  Widget _contactCard(IconData icon, String label, String action, Color color) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$action: $label'))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Column(children: [
          Container(width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22)),
          const SizedBox(height: 8),
          Text(action, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
        ])));
  }
}

class _FAQ {
  final String question;
  final String answer;
  const _FAQ(this.question, this.answer);
}


// ─────────────────────────────────────────────────────────────────────────────
// lib/screens/profile/about_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  static const _pink  = Color(0xFFE8325A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F0),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: const Text('About Mussa Cake',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200))),

      body: SingleChildScrollView(
        child: Column(children: [

          // Hero section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF2C1810), Color(0xFF5C3317)])),
            child: Column(children: [
              Container(width: 88, height: 88,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
                child: const Icon(Icons.cake_rounded, color: Colors.white, size: 48)),
              const SizedBox(height: 16),
              const Text('Mussa Cake', style: TextStyle(color: Colors.white, fontSize: 26,
                fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 6),
              Text('Toleo 1.0.0', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
            ])),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [

              // About text
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
                child: const Text(
                  'Mussa Cake ni programu ya kuagiza keki bora zaidi Dar es Salaam, Tanzania. '
                  'Tunatengeneza keki za harusi, siku za kuzaliwa, maadhimisho, na matukio maalum. '
                  'Kila keki inatengenezwa kwa upendo na malighafi ya hali ya juu.',
                  style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.7),
                  textAlign: TextAlign.center)),

              const SizedBox(height: 16),

              // Info tiles
              _infoTile(Icons.location_on_outlined, 'Anwani', 'Kinondoni, Dar es Salaam, Tanzania'),
              _infoTile(Icons.phone_outlined,       'Simu',   '+255 712 345 678'),
              _infoTile(Icons.email_outlined,       'Barua Pepe', 'info@mussacake.co.tz'),
              _infoTile(Icons.access_time_outlined, 'Masaa ya Kazi', 'Jumatatu - Jumapili: 7:00 - 21:00'),

              const SizedBox(height: 16),

              // Social
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _socialBtn(Icons.facebook,   const Color(0xFF1877F2)),
                const SizedBox(width: 16),
                _socialBtn(Icons.camera_alt_outlined, const Color(0xFFE1306C)),
                const SizedBox(width: 16),
                _socialBtn(Icons.phone_android_rounded, const Color(0xFF25D366)),
              ]),

              const SizedBox(height: 24),

              Text('© 2024 Mussa Cake. Haki zote zimehifadhiwa.',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                textAlign: TextAlign.center),

              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton(onPressed: () {}, child: const Text('Masharti ya Huduma',
                  style: TextStyle(color: _pink, fontSize: 12))),
                Text('•', style: TextStyle(color: Colors.grey.shade400)),
                TextButton(onPressed: () {}, child: const Text('Sera ya Faragha',
                  style: TextStyle(color: _pink, fontSize: 12))),
              ]),
            ])),
        ])));
  }

  static Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Row(children: [
        Container(width: 38, height: 38,
          decoration: const BoxDecoration(color: Color(0xFFFFEBEF), shape: BoxShape.circle),
          child: Icon(icon, color: _pink, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(value,  style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        ])),
      ]));
  }

  static Widget _socialBtn(IconData icon, Color color) {
    return Container(width: 48, height: 48,
      decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 24));
  }
}