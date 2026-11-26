import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key, required this.user});
  final AppUser user;

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ShopEase', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)), backgroundColor: const Color(0xFF172A5A), foregroundColor: Colors.white, automaticallyImplyLeading: false, elevation: 0),
    body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
      const SizedBox(height: 22), Align(alignment: Alignment.centerLeft, child: Text('Hi, ${user.name}', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF172A5A)))),
      const Align(alignment: Alignment.centerLeft, child: Text('Welcome to your store', style: TextStyle(color: Color(0xFF7A8497), fontSize: 14))),
      const Spacer(),
      Container(width: 190, height: 190, decoration: BoxDecoration(color: const Color(0xFFEAF0FA), borderRadius: BorderRadius.circular(48)), child: const Icon(Icons.shopping_cart_rounded, size: 104, color: Color(0xFF9DBBE3))),
      const SizedBox(height: 30), const Text('Products coming soon', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF172A5A))),
      const SizedBox(height: 10), const Text('We are stocking the shelves.\nCheck back after Assignment 2.', textAlign: TextAlign.center, style: TextStyle(height: 1.5, color: Color(0xFF7A8497), fontSize: 14)),
      const Spacer(),
      ElevatedButton.icon(onPressed: () => _logout(context), icon: const Icon(Icons.logout_rounded), label: const Text('LOG OUT')),
      const SizedBox(height: 8),
    ]))),
  );
}
