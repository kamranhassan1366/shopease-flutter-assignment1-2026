import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'product_list_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  final _auth = AuthService();

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await _auth.signIn(email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => ProductListScreen(user: user)), (_) => false);
    } catch (e) { if (mounted) _message(e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _forgotPassword() async {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      _message('Enter a valid email address first.'); return;
    }
    try { await _auth.resetPassword(_email.text.trim()); if (mounted) _message(AuthService.firebaseEnabled ? 'Password reset email sent.' : 'Demo mode: account exists. Connect Firebase to send a real reset email.'); }
    catch (e) { if (mounted) _message(e.toString().replaceFirst('Exception: ', '')); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(25), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const _BrandMark(), const SizedBox(height: 30),
    const Text('Welcome back', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF172A5A))),
    const SizedBox(height: 8), const Text('Log in to continue shopping', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF7A8497))),
    const SizedBox(height: 34),
    const _FieldLabel('EMAIL'), const SizedBox(height: 9),
    TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.mail_outline_rounded)), validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? 'Enter a valid email address' : null),
    const SizedBox(height: 19), const _FieldLabel('PASSWORD'), const SizedBox(height: 9),
    TextFormField(controller: _password, obscureText: _obscure, textInputAction: TextInputAction.done, autofillHints: const [AutofillHints.password], decoration: InputDecoration(hintText: 'At least 6 characters', prefixIcon: const Icon(Icons.lock_outline_rounded), suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined))), validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null, onFieldSubmitted: (_) => _login()),
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _loading ? null : _forgotPassword, child: const Text('Forgot password?'))),
    const SizedBox(height: 10), ElevatedButton(onPressed: _loading ? null : _login, child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('LOG IN')),
    const SizedBox(height: 22), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('New here? ', style: TextStyle(color: Color(0xFF7A8497))), TextButton(onPressed: _loading ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())), child: const Text('Sign up', style: TextStyle(fontWeight: FontWeight.w700))) ]),
    if (!AuthService.firebaseEnabled) const _DemoNotice(),
  ])))))));
}

class _BrandMark extends StatelessWidget { const _BrandMark(); @override Widget build(BuildContext context) => Center(child: Container(width: 76, height: 76, decoration: BoxDecoration(color: const Color(0xFF172A5A), borderRadius: BorderRadius.circular(23), boxShadow: [BoxShadow(color: const Color(0xFF172A5A).withOpacity(.18), blurRadius: 20, offset: const Offset(0, 8))]), child: const Icon(Icons.shopping_bag_rounded, color: Color(0xFFF4AB3E), size: 39))); }
class _FieldLabel extends StatelessWidget { const _FieldLabel(this.text); final String text; @override Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF667085))); }
class _DemoNotice extends StatelessWidget { const _DemoNotice(); @override Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF5E5), borderRadius: BorderRadius.circular(12)), child: const Text('Demo mode is active. Accounts are stored on this device. Connect your Firebase project for real online authentication.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF805A1B)))); }
