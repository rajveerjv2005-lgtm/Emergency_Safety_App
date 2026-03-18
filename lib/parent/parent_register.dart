import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emeregency_safety_app/child/child_login_screen.dart';
import 'package:emeregency_safety_app/model/user_model.dart';
import 'package:emeregency_safety_app/utils/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
//import 'package:emeregency_safety_app/components/PrimaryButton.dart';
import 'package:emeregency_safety_app/components/custom_textfield.dart';

class RegisterParentScreen extends StatefulWidget {
  @override
  State<RegisterParentScreen> createState() => _RegisterParentScreenState();
}

class _RegisterParentScreenState extends State<RegisterParentScreen> {
  bool isPasswordShown = true;
  bool isRetypePasswordShown = true;
  final _formKey = GlobalKey<FormState>();
  final _formData = Map<String, Object>();
  bool isLoading = false;

  final Color primaryPurple = Color(0xFF8E24AA);

  _onSubmit() async {
    _formKey.currentState!.save();
    if (_formData['password'] != _formData['rpassword']) {
      dialogueBox(context, 'Passwords do not match!');
    } else {
      setState(() => isLoading = true);
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
                email: _formData['gemail'].toString(),
                password: _formData['password'].toString());

        if (userCredential.user != null) {
          final String uid = userCredential.user!.uid;
          DocumentReference<Map<String, dynamic>> db =
              FirebaseFirestore.instance.collection('users').doc(uid);

          final user = UserModel(
            name: _formData['name'].toString(),
            phone: _formData['phone'].toString(),
            childEmail: _formData['cemail'].toString(),
            guardianEmail: _formData['gemail'].toString(),
            id: uid,
            type: 'parent',
          );

          await db.set(user.toJson());
          setState(() => isLoading = false);
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => LoginScreen()));
        }
      } catch (e) {
        setState(() => isLoading = false);
        dialogueBox(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0)],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white30, width: 2),
                        ),
                        child: Icon(
                          Icons.family_restroom_rounded,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text("Emergency Safety",
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text("Guardian Control Panel",
                          style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: ClipPath(
                          clipper: ShieldClipper(),
                          child: Container(
                            width: double.infinity,
                            color: Colors.white,
                            padding: EdgeInsets.fromLTRB(25, 40, 25, 100),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  Text("Parent Registration",
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: primaryPurple)),
                                  const SizedBox(height: 25),
                                  CustomTextField(
                                    hintText: 'Full Name',
                                    prefix: Icon(Icons.person, color: primaryPurple),
                                    onsave: (v) => _formData['name'] = v!,
                                    validate: (v) => (v!.isEmpty) ? 'Required' : null,
                                  ),
                                  const SizedBox(height: 15),
                                  CustomTextField(
                                    hintText: 'Parent Email',
                                    prefix: Icon(Icons.email, color: primaryPurple),
                                    onsave: (v) => _formData['gemail'] = v!,
                                    validate: (v) => (!v!.contains("@")) ? 'Invalid email' : null,
                                  ),
                                  const SizedBox(height: 15),
                                  CustomTextField(
                                    hintText: 'Child Email to Monitor',
                                    prefix: Icon(Icons.child_care, color: primaryPurple),
                                    onsave: (v) => _formData['cemail'] = v!,
                                    validate: (v) => (!v!.contains("@")) ? 'Invalid email' : null,
                                  ),
                                  const SizedBox(height: 15),
                                  CustomTextField(
                                    hintText: 'Password',
                                    isPassword: isPasswordShown,
                                    prefix: Icon(Icons.lock, color: primaryPurple),
                                    suffix: IconButton(
                                      onPressed: () => setState(() => isPasswordShown = !isPasswordShown),
                                      icon: Icon(isPasswordShown ? Icons.visibility_off : Icons.visibility),
                                    ),
                                    onsave: (v) => _formData['password'] = v!,
                                  ),
                                  const SizedBox(height: 15),
                                  CustomTextField(
                                    hintText: 'Retype Password',
                                    isPassword: isRetypePasswordShown,
                                    prefix: Icon(Icons.lock_reset, color: primaryPurple),
                                    onsave: (v) => _formData['rpassword'] = v!,
                                  ),
                                  const SizedBox(height: 30),

                                  // GRADIENT REGISTER BUTTON
                                  Container(
                                    width: double.infinity,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0)],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black26,
                                          offset: Offset(0, 4),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        if (_formKey.currentState!.validate()) {
                                          _onSubmit();
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: Text(
                                        'REGISTER',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text("Back to Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class ShieldClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    double width = size.width;
    double height = size.height;
    path.moveTo(0, 40); 
    path.quadraticBezierTo(width / 2, 0, width, 40); 
    path.lineTo(width, height - 80); 
    path.quadraticBezierTo(width, height - 30, width / 2, height); 
    path.quadraticBezierTo(0, height - 30, 0, height - 80);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}