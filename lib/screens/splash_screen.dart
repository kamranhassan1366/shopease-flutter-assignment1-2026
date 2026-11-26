import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'product_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final user = await AuthService().currentUser();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => user == null ? const LoginScreen() : ProductListScreen(user: user),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF172A5A),
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 112, height: 112, decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(30)),
        child: const Icon(Icons.shopping_cart_rounded, size: 66, color: Color(0xFFF4AB3E))),
      const SizedBox(height: 22),
      const Text('ShopEase', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: .4)),
      const SizedBox(height: 7),
      const Text('Shop smart, shop easy', style: TextStyle(color: Colors.white70, fontSize: 15)),
      const SizedBox(height: 42),
      const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFF4AB3E))),
    ])),
  );
}
