import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emeregency_safety_app/child/child_login_screen.dart';
import 'package:emeregency_safety_app/model/user_model.dart';
import 'package:emeregency_safety_app/utils/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
//import 'package:emeregency_safety_app/components/PrimaryButton.dart';
//import 'package:emeregency_safety_app/components/SecondaryButton.dart';
import 'package:emeregency_safety_app/components/custom_textfield.dart';

class RegisterChildScreen extends StatefulWidget {
  @override
  State<RegisterChildScreen> createState() => _RegisterChildScreenState();
}

class _RegisterChildScreenState extends State<RegisterChildScreen> {
  bool isPasswordShown = true;
  bool isRetypePasswordShown = true;
  final _formKey = GlobalKey<FormState>();
  final _formData = Map<String, Object>();
  bool isLoading = false;

  // Colors based on your Login Image
  final Color primaryPurple = Color(0xFF8E24AA); 
  final Color lightPurple = Color(0xFFAB47BC);

  _onSubmit() async {
    _formKey.currentState!.save();
    if (_formData['password'] != _formData['rpassword']) {
      dialogueBox(context, 'Passwords do not match!');
    } else {
      setState(() => isLoading = true);
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
                email: _formData['cemail'].toString(),
                password: _formData['password'].toString());

        if (userCredential.user != null) {
          final v = userCredential.user!.uid;
          DocumentReference<Map<String, dynamic>> db =
              FirebaseFirestore.instance.collection('users').doc(v);

          final user = UserModel(
            name: _formData['name'].toString(),
            phone: _formData['phone'].toString(),
            childEmail: _formData['cemail'].toString(),
            guardianEmail: _formData['gemail'].toString(),
            id: v,
            type: 'child',
          );

          await db.set(user.toJson());
          setState(() => isLoading = false);
          goTo(context, LoginScreen());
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
        decoration: BoxDecoration(
          // EXACT PURPLE GRADIENT FROM YOUR IMAGE
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7B1FA2), // Deep Purple
              Color(0xFF9C27B0), // Medium Purple
            ],
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      // Shield/Logo Icon
                      Icon(Icons.shield, size: 80, color: Colors.white),
                      const SizedBox(height: 10),
                      Text(
                        "Emergency Safety",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      Text(
                        "Create your child account",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 30),
                      
                      // White Bottom Container (Card Style)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(50),
                            topRight: Radius.circular(50),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              CustomTextField(
                                hintText: 'Full Name',
                                prefix: Icon(Icons.person, color: primaryPurple),
                                onsave: (v) => _formData['name'] = v!,
                                validate: (v) => (v!.isEmpty) ? 'Enter name' : null,
                              ),
                              const SizedBox(height: 15),
                              CustomTextField(
                                hintText: 'Phone',
                                keyboardtype: TextInputType.phone,
                                prefix: Icon(Icons.phone, color: primaryPurple),
                                onsave: (v) => _formData['phone'] = v!,
                                validate: (v) => (v!.length < 10) ? 'Valid phone required' : null,
                              ),
                              const SizedBox(height: 15),
                              CustomTextField(
                                hintText: 'Email',
                                keyboardtype: TextInputType.emailAddress,
                                prefix: Icon(Icons.email, color: primaryPurple),
                                onsave: (v) => _formData['cemail'] = v!,
                                validate: (v) => (!v!.contains("@")) ? 'Invalid email' : null,
                              ),
                              const SizedBox(height: 15),
                              CustomTextField(
                                hintText: 'Guardian Email',
                                prefix: Icon(Icons.security, color: primaryPurple),
                                onsave: (v) => _formData['gemail'] = v!,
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
                                validate: (v) => (v!.length < 6) ? 'Min 6 chars' : null,
                              ),
                              const SizedBox(height: 15),
                              CustomTextField(
                                hintText: 'Retype Password',
                                isPassword: isRetypePasswordShown,
                                prefix: Icon(Icons.lock_reset, color: primaryPurple),
                                suffix: IconButton(
                                  onPressed: () => setState(() => isRetypePasswordShown = !isRetypePasswordShown),
                                  icon: Icon(isRetypePasswordShown ? Icons.visibility_off : Icons.visibility),
                                ),
                                onsave: (v) => _formData['rpassword'] = v!,
                                validate: (v) => (v!.isEmpty) ? 'Required' : null,
                              ),
                              const SizedBox(height: 30),
                              
                              // Submit Button styled like your Login button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryPurple,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: Text("REGISTER", style: TextStyle(color: Colors.white, fontSize: 18)),
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      _onSubmit();
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextButton(
                                onPressed: () => goTo(context, LoginScreen()),
                                child: Text("Already have an account? Login", style: TextStyle(color: primaryPurple)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}