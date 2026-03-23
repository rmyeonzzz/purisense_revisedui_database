import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _nameController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  void _login() async {
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar("Please enter your name");
      return;
    }

    setState(() => _isLoading = true);

    final users = await _dbHelper.getUsers();
    var user = users.firstWhere(
          (u) => u['user_name'].toString().toLowerCase() == name.toLowerCase(),
      orElse: () => {},
    );

    setState(() => _isLoading = false);

    if (user.isEmpty) {
      _showSnackBar("User not found. Please sign up.");
    } else {
      _showSnackBar("Welcome back, $name");
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AirScoreScreen()),
        );
      }
    }
  }

  void _signUp() async {
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnackBar("Please enter a name to register");
      return;
    }

    setState(() => _isLoading = true);

    final users = await _dbHelper.getUsers();
    bool exists = users.any((u) => u['user_name'].toString().toLowerCase() == name.toLowerCase());

    if (exists) {
      _showSnackBar("User already exists. Please login.");
    } else {
      int id = await _dbHelper.insertUser(name);
      _showSnackBar("Account created! Welcome, $name.");

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AirScoreScreen()),
        );
      }
    }

    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD1E4F3), Color(0xFFE8F1F8)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 80.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.air_rounded, size: 80, color: Color(0xFF004B87)),
                  const SizedBox(height: 20),
                  const Text(
                    "PuriSense",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF001D3D),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Breathe cleaner, live better",
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 60),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "User Name",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Login Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004B87),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                        "Login",
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Sign Up Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _signUp,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF004B87), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "Create Account",
                        style: TextStyle(fontSize: 18, color: Color(0xFF004B87), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}