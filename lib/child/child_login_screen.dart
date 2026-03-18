import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emeregency_safety_app/child/register_child.dart';
import 'package:emeregency_safety_app/parent/parent_register.dart';
import 'package:emeregency_safety_app/parent/parent_home_screen.dart';
import 'package:emeregency_safety_app/bottom_screens/bottom_page.dart';
import 'package:emeregency_safety_app/db/share_pref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final LocalAuthentication auth = LocalAuthentication();
  
  bool isPasswordHidden = true;
  bool isLoading = false;

  final Color primaryPurple = const Color(0xFF8E24AA);
  final Color secondaryBlue = const Color(0xFF3949AB);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- DATABASE HELPER ---
  Future<void> _checkAndSaveUser(User user) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    String userType = 'child'; 
    
    if (!doc.exists) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': user.email,
        'uid': user.uid,
        'type': 'child', 
        'name': user.displayName ?? "User",
        'profilePic': user.photoURL ?? "",
      });
    } else {
      userType = doc['type'];
    }
    
    await MySharedPrefference.saveUserType(userType);
    _navigateToHome(userType);
  }

  void _navigateToHome(String type) {
    if (type == 'parent') {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => ParentHomeScreen()), (route) => false);
    } else {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => BottomPage()), (route) => false);
    }
  }

  // --- FORGOT PASSWORD (FIXED) ---
  Future<void> _handleForgotPassword() async {
    if (_emailController.text.trim().isEmpty) {
      _showError("Please enter your email first to reset password");
      return;
    }
    try {
      setState(() => isLoading = true);
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());
      _showSuccess("Password reset link sent to ${_emailController.text.trim()}");
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? "Failed to send reset email");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- GOOGLE LOGIN ---
  Future<void> _handleGoogleLogin() async {
    try {
      setState(() => isLoading = true);
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

      if (googleAuth != null) {
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
        if (userCredential.user != null) {
          await _checkAndSaveUser(userCredential.user!);
        }
      }
    } catch (e) {
      _showError("Google Login Failed: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- EMAIL LOGIN ---
  Future<void> _handleEmailLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (userCredential.user != null) {
        await _checkAndSaveUser(userCredential.user!);
      }
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? "Login failed");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF7B1FA2), const Color(0xFF9C27B0)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 70),
            const Icon(Icons.shield_rounded, size: 80, color: Colors.white),
            const Text("Emergency Safety", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            const Text("Your safety is our priority", style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 30),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(50), topRight: Radius.circular(50)),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Login", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryPurple)),
                        const SizedBox(height: 25),
                        _buildTextField(_emailController, "Email", Icons.email_outlined, false),
                        const SizedBox(height: 15),
                        _buildTextField(_passwordController, "Password", Icons.lock_outline, true),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _handleForgotPassword, // AB YE KAAM KAREGA
                            child: Text("Forgot Password?", style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _handleEmailLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryPurple,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            child: isLoading 
                              ? const CircularProgressIndicator(color: Colors.white) 
                              : const Text("LOGIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Center(child: Text("OR LOGIN WITH", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialIcon(Icons.g_mobiledata_rounded, Colors.red, _handleGoogleLogin),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("No account? Register as "),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterChildScreen())),
                              child: Text("Child", style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold)),
                            ),
                            const Text(" or "),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterParentScreen())),
                              child: Text("Parent", style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, bool isPassword) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? isPasswordHidden : false,
      validator: (v) => (v == null || v.isEmpty) ? "Field required" : null,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: primaryPurple),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(isPasswordHidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => isPasswordHidden = !isPasswordHidden),
        ) : null,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _socialIcon(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)]),
        child: Icon(icon, size: 40, color: color),
      ),
    );
  }
}