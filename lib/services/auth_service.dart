import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../firebase_options.dart';

class AppUser {
  const AppUser({required this.id, required this.email, required this.name});
  final String id;
  final String email;
  final String name;
}

class AuthService {
  static bool get firebaseEnabled => DefaultFirebaseOptions.configured;

  Future<AppUser?> currentUser() async {
    if (firebaseEnabled) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;
      var name = user.displayName ?? user.email?.split('@').first ?? 'Shopper';
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        name = (doc.data()?['name'] as String?) ?? name;
      } catch (_) {}
      return AppUser(id: user.uid, email: user.email ?? '', name: name);
    }
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('session_id');
    if (id == null) return null;
    return AppUser(id: id, email: prefs.getString('session_email') ?? '', name: prefs.getString('session_name') ?? 'Shopper');
  }

  Future<AppUser> signUp({required String name, required String email, required String password}) async {
    if (firebaseEnabled) {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      await credential.user!.updateDisplayName(name);
      await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
        'name': name, 'email': email, 'createdAt': FieldValue.serverTimestamp(),
      });
      return AppUser(id: credential.user!.uid, email: email, name: name);
    }
    final prefs = await SharedPreferences.getInstance();
    final key = 'account_${email.toLowerCase()}';
    if (prefs.containsKey(key)) throw Exception('This email is already registered. Please log in.');
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await prefs.setString(key, '$password|$name|$id');
    await _saveSession(prefs, id, email, name);
    return AppUser(id: id, email: email, name: name);
  }

  Future<AppUser> signIn({required String email, required String password}) async {
    if (firebaseEnabled) {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      return (await currentUser()) ?? AppUser(id: credential.user!.uid, email: email, name: 'Shopper');
    }
    final prefs = await SharedPreferences.getInstance();
    final record = prefs.getString('account_${email.toLowerCase()}');
    if (record == null) throw Exception('No account found for this email. Please sign up first.');
    final parts = record.split('|');
    if (parts.length < 3 || parts[0] != password) throw Exception('Incorrect email or password.');
    await _saveSession(prefs, parts[2], email, parts[1]);
    return AppUser(id: parts[2], email: email, name: parts[1]);
  }

  Future<void> resetPassword(String email) async {
    if (firebaseEnabled) {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('account_${email.toLowerCase()}')) throw Exception('No account found for this email.');
  }

  Future<void> signOut() async {
    if (firebaseEnabled) {
      await FirebaseAuth.instance.signOut();
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_id');
      await prefs.remove('session_email');
      await prefs.remove('session_name');
    }
  }

  Future<void> _saveSession(SharedPreferences prefs, String id, String email, String name) async {
    await prefs.setString('session_id', id);
    await prefs.setString('session_email', email);
    await prefs.setString('session_name', name);
  }
}
