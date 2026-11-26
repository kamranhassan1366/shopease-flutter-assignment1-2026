import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'product_list_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;
  bool _hideConfirm = true;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _password.dispose(); _confirm.dispose(); super.dispose(); }

  void _message(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await AuthService().signUp(name: _name.text.trim(), email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => ProductListScreen(user: user)), (_) => false);
    } catch (e) { if (mounted) _message(e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(25), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: _loading ? null : () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_rounded))),
    const SizedBox(height: 10), const Icon(Icons.person_add_alt_1_rounded, size: 52, color: Color(0xFFF0A333)), const SizedBox(height: 15),
    const Text('Create account', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF172A5A))),
    const SizedBox(height: 8), const Text('Join ShopEase and shop with ease', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF7A8497))),
    const SizedBox(height: 30),
    _field('FULL NAME', _name, 'Your full name', Icons.person_outline_rounded, validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null, textCapitalization: TextCapitalization.words),
    const SizedBox(height: 17),
    _field('EMAIL', _email, 'you@example.com', Icons.mail_outline_rounded, keyboard: TextInputType.emailAddress, validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? 'Enter a valid email address' : null),
    const SizedBox(height: 17),
    _field('PASSWORD', _password, 'At least 6 characters', Icons.lock_outline_rounded, obscure: _hidePassword, suffix: IconButton(onPressed: () => setState(() => _hidePassword = !_hidePassword), icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined)), validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null),
    const SizedBox(height: 17),
    _field('CONFIRM PASSWORD', _confirm, 'Re-enter your password', Icons.lock_outline_rounded, obscure: _hideConfirm, suffix: IconButton(onPressed: () => setState(() => _hideConfirm = !_hideConfirm), icon: Icon(_hideConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined)), validator: (v) => v != _password.text ? 'Passwords do not match' : null),
    const SizedBox(height: 27), ElevatedButton(onPressed: _loading ? null : _signUp, child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('CREATE ACCOUNT')),
    const SizedBox(height: 16), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('Have an account? ', style: TextStyle(color: Color(0xFF7A8497))), TextButton(onPressed: _loading ? null : () => Navigator.pop(context), child: const Text('Log in', style: TextStyle(fontWeight: FontWeight.w700))) ]),
  ])))))));

  Widget _field(String label, TextEditingController controller, String hint, IconData icon, {String? Function(String?)? validator, TextInputType? keyboard, bool obscure = false, Widget? suffix, TextCapitalization textCapitalization = TextCapitalization.none}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF667085))), const SizedBox(height: 8),
    TextFormField(controller: controller, keyboardType: keyboard, obscureText: obscure, textCapitalization: textCapitalization, decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon), suffixIcon: suffix), validator: validator),
  ]);
}
