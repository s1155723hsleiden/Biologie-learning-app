import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../const.dart';
import '../main_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    final String username = _usernameController.text.trim();
    if (username.isEmpty) {
      _showMessage("Vul een gebruikersnaam in");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Log anoniem in
      final UserCredential userCredential = await FirebaseAuth.instance.signInAnonymously();
      final User? user = userCredential.user;

      if (user != null) {
        // 2. Update displaynaam
        await user.updateDisplayName(username);

        // 3. Sla de gebruiker op in Firestore (Database: uxademed1)
        await FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'uxademed1')
            .collection('leaderboard')
            .doc(user.uid)
            .set({
          'username': username,
          'uid': user.uid,
          'score': 0, 
          'timestamp': FieldValue.serverTimestamp(),
          'photoId': Random().nextInt(32) + 1,
        }, SetOptions(merge: true));

        // 4. Bewaar lokaal
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', username);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainLayout()),
          );
        }
      }
    } catch (e) {
      if (mounted) _showMessage("Inloggen mislukt: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_circle, size: 100, color: primaryColor),
            const SizedBox(height: 20),
            const Text("Welkom bij StudieSTAP", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Voer een gebruikersnaam in om te beginnen"),
            const SizedBox(height: 10),
            const Text(
              "Let op: Gebruik een bijnaam, niet je echte naam.",
              style: TextStyle(fontSize: 12, color: Colors.red,),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: "Gebruikersnaam",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Starten", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
