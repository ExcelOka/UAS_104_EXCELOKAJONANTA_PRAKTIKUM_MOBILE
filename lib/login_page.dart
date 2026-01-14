import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  final String _validUsername = "uas";
  final String _validPassword = "uas123";

  void _login() async {
    String inputUser = _userController.text.trim();
    String inputPass = _passController.text.trim();

    if (inputUser == _validUsername && inputPass == _validPassword) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', inputUser);

      if (!mounted) return;
      Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Username atau Password Salah!"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset true agar layout bergeser saat keyboard muncul
      resizeToAvoidBottomInset: true, 
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6A11CB), 
              Color(0xFFB06AB3),
            ],
          ),
        ),
        child: Center(
          // SingleChildScrollView agar bisa di-scroll & tidak overflow di HP kecil
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Container(
              width: 360,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
              decoration: BoxDecoration(
                // Menggunakan putih transparan tanpa blur (sangat enteng)
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Login\nOka NotePad",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  _buildTextField("Username", Icons.person_outline, _userController),
                  const SizedBox(height: 25),
                  
                  _buildTextField("Password", Icons.lock_outline, _passController, isPassword: true),
                  
                  const SizedBox(height: 20),
                  
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 16, color: Colors.white.withOpacity(0.7)),
                      const SizedBox(width: 8),
                      const Text("Remember me", style: TextStyle(color: Colors.white, fontSize: 13)),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Tombol Login
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 4,
                      ),
                      child: const Text(
                        "Login",
                        style: TextStyle(
                          color: Color(0xFFC622DC), 
                          fontWeight: FontWeight.bold, 
                          fontSize: 17
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  const Text(
                    "Login UAS: uas / uas123",
                    style: TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white, fontSize: 15),
        suffixIcon: Icon(icon, color: Colors.white, size: 24),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white54, width: 1.5),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white, width: 2.5),
        ),
      ),
    );
  }
}