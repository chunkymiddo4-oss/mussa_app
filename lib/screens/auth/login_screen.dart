// lib/screens/auth/login_screen.dart

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../firebase/auth_service.dart';
import '../home/home_screen.dart';
import '../admin/admin_home_screen.dart';

class LoginScreen extends StatefulWidget {
  final int initialTab;
  const LoginScreen({super.key, this.initialTab = 0});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  // Sign-in
  final _signInEmailCtrl    = TextEditingController();
  final _signInPasswordCtrl = TextEditingController();
  bool _signInObscure  = true;
  bool _signInLoading  = false;

  // Sign-up
  final _signUpNameCtrl     = TextEditingController();
  final _signUpEmailCtrl    = TextEditingController();
  final _signUpPhoneCtrl    = TextEditingController();
  final _signUpPasswordCtrl = TextEditingController();
  final _signUpConfirmCtrl  = TextEditingController();
  bool _signUpObscure        = true;
  bool _signUpConfirmObscure = true;
  bool _signUpLoading        = false;

  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: widget.initialTab);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [
      _signInEmailCtrl, _signInPasswordCtrl,
      _signUpNameCtrl, _signUpEmailCtrl, _signUpPhoneCtrl,
      _signUpPasswordCtrl, _signUpConfirmCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  // ── Sign In ───────────────────────────────────────────────────────────────
  Future<void> _signIn() async {
    if (_signInEmailCtrl.text.trim().isEmpty ||
        _signInPasswordCtrl.text.trim().isEmpty) {
      _snack('Please fill in all fields');
      return;
    }
    setState(() => _signInLoading = true);

    final result = await _authService.loginUser(
      email:    _signInEmailCtrl.text.trim(),
      password: _signInPasswordCtrl.text.trim(),
    );

    setState(() => _signInLoading = false);
    if (!mounted) return;

    if (result['success'] == true) {
      final role      = result['role']     as String;
      final fullName  = result['fullName'] as String;
      final firstName = fullName.isNotEmpty
          ? fullName.split(' ').first
          : 'Customer';

      if (role == 'admin') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(
                builder: (_) => AdminHomeScreen(adminName: fullName)));
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(
                builder: (_) => HomeScreen(userName: firstName)));
      }
    } else {
      _snack(result['error'] ?? 'Login failed');
    }
  }

  // ── Sign Up ───────────────────────────────────────────────────────────────
  Future<void> _signUp() async {
    if ([_signUpNameCtrl, _signUpEmailCtrl, _signUpPasswordCtrl]
        .any((c) => c.text.trim().isEmpty)) {
      _snack('Please fill in all required fields');
      return;
    }
    if (_signUpPasswordCtrl.text != _signUpConfirmCtrl.text) {
      _snack('Passwords do not match');
      return;
    }
    if (_signUpPasswordCtrl.text.length < 6) {
      _snack('Password must be at least 6 characters');
      return;
    }
    setState(() => _signUpLoading = true);

    final result = await _authService.registerUser(
      fullName: _signUpNameCtrl.text.trim(),
      email:    _signUpEmailCtrl.text.trim(),
      password: _signUpPasswordCtrl.text.trim(),
      phone:    _signUpPhoneCtrl.text.trim(),
      role:     'user',
    );

    setState(() => _signUpLoading = false);
    if (!mounted) return;

    if (result == 'success') {
      _snack('Account created! Please sign in.');
      // Clear sign-up fields
      for (final c in [
        _signUpNameCtrl, _signUpEmailCtrl,
        _signUpPhoneCtrl, _signUpPasswordCtrl, _signUpConfirmCtrl,
      ]) { c.clear(); }
      _tabController.animateTo(0);
    } else {
      _snack(result);
    }
  }

  // ── Forgot password ───────────────────────────────────────────────────────
  void _showForgotPassword() {
    final emailCtrl = TextEditingController();
    bool isSending  = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSS) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Reset Password',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'Enter your email address',
              prefixIcon: const Icon(Icons.email_outlined,
                  color: AppColors.primary),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: const UnderlineInputBorder(
                  borderSide:
                      BorderSide(color: AppColors.primary)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      if (emailCtrl.text.trim().isEmpty) {
                        _snack('Please enter your email address');
                        return;
                      }
                      setSS(() => isSending = true);

                      // ← Real Firebase password reset
                      final res = await _authService
                          .sendPasswordReset(emailCtrl.text.trim());

                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);

                      if (res == 'success') {
                        _snack(
                            'Reset link sent! Check your inbox.',
                            isError: false);
                      } else {
                        _snack(res);
                      }
                    },
              child: isSending
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Send'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Snack ─────────────────────────────────────────────────────────────────
  void _snack(String msg, {bool isError = true}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.primary : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ));

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(children: [
        _buildTopImage(),
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft:  Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTabs(),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _tabController.index == 0
                          ? _buildSignInForm()
                          : _buildSignUpForm(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildTopImage() {
    return SizedBox(
      height: 240, width: double.infinity,
      child: Image.network(
        'https://images.unsplash.com/photo-1606890737304-57a1ca8a5b62?w=800',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFFFFF0F3),
          child: const Center(
            child: Icon(Icons.cake, size: 100, color: AppColors.primary))),
      ),
    );
  }

  Widget _buildTabs() {
    return Row(children: [
      _tabLabel('Sign In', 0),
      const SizedBox(width: 28),
      _tabLabel('Sign Up', 1),
    ]);
  }

  Widget _tabLabel(String text, int index) {
    final selected = _tabController.index == index;
    return GestureDetector(
      onTap: () => setState(() => _tabController.animateTo(index)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.black : Colors.grey.shade400)),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 3,
          width: selected ? 60 : 0,
          decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2)),
        ),
      ]),
    );
  }

  // ── Sign-in form ──────────────────────────────────────────────────────────
  Widget _buildSignInForm() {
    return Column(
      key: const ValueKey('signIn'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          ctrl: _signInEmailCtrl,
          hint: 'Email Address',
          icon: Icons.email_outlined,
          type: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _field(
          ctrl: _signInPasswordCtrl,
          hint: 'Password',
          icon: Icons.lock_outline,
          obscure: _signInObscure,
          onToggle: () =>
              setState(() => _signInObscure = !_signInObscure),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _showForgotPassword,
            child: const Text('Forgot Password?',
                style: TextStyle(color: AppColors.primary)),
          ),
        ),
        const SizedBox(height: 8),
        _primaryBtn('Sign In', _signInLoading, _signIn),
        const SizedBox(height: 24),
        _orDivider(),
        const SizedBox(height: 24),
        _socialRow(),
      ],
    );
  }

  // ── Sign-up form ──────────────────────────────────────────────────────────
  Widget _buildSignUpForm() {
    return Column(
      key: const ValueKey('signUp'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(ctrl: _signUpNameCtrl,     hint: 'Full Name',        icon: Icons.person_outline),
        const SizedBox(height: 16),
        _field(ctrl: _signUpEmailCtrl,    hint: 'Email Address',    icon: Icons.email_outlined,  type: TextInputType.emailAddress),
        const SizedBox(height: 16),
        _field(ctrl: _signUpPhoneCtrl,    hint: 'Phone Number',     icon: Icons.phone_outlined,  type: TextInputType.phone),
        const SizedBox(height: 16),
        _field(
          ctrl: _signUpPasswordCtrl,
          hint: 'Password',
          icon: Icons.lock_outline,
          obscure: _signUpObscure,
          onToggle: () => setState(() => _signUpObscure = !_signUpObscure),
        ),
        const SizedBox(height: 16),
        _field(
          ctrl: _signUpConfirmCtrl,
          hint: 'Confirm Password',
          icon: Icons.lock_outline,
          obscure: _signUpConfirmObscure,
          onToggle: () =>
              setState(() => _signUpConfirmObscure = !_signUpConfirmObscure),
        ),
        const SizedBox(height: 32),
        _primaryBtn('Create Account', _signUpLoading, _signUp),
      ],
    );
  }

  // ── Shared form widgets ───────────────────────────────────────────────────
  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggle,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: type,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
        suffixIcon: onToggle != null
            ? IconButton(
                icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey.shade400, size: 20),
                onPressed: onToggle)
            : null,
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: const UnderlineInputBorder(
            borderSide:
                BorderSide(color: AppColors.primary, width: 2)),
        contentPadding: const EdgeInsets.only(bottom: 8),
      ),
    );
  }

  Widget _primaryBtn(String label, bool loading, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity, height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30)),
          elevation: 3,
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(label,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _orDivider() {
    return Row(children: [
      Expanded(child: Divider(color: Colors.grey.shade300)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Text('or',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
      ),
      Expanded(child: Divider(color: Colors.grey.shade300)),
    ]);
  }

  Widget _socialRow() {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _socialBtn(
        child: RichText(
            text: const TextSpan(
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                children: [
              TextSpan(text: 'G',
                  style: TextStyle(color: Color(0xFF4285F4))),
            ])),
        onTap: () => _snack('Google sign-in coming soon!', isError: false),
      ),
      const SizedBox(width: 20),
      _socialBtn(
        child: const Icon(Icons.facebook,
            color: Color(0xFF1877F2), size: 26),
        onTap: () =>
            _snack('Facebook sign-in coming soon!', isError: false),
      ),
    ]);
  }

  Widget _socialBtn(
      {required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border:
              Border.all(color: Colors.grey.shade200, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}