import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import 'package:emeregency_safety_app/child/bottom_page.dart';
import 'package:emeregency_safety_app/child/bottom_screens/profile_page.dart';
import 'package:emeregency_safety_app/utils/constants.dart';
import 'package:emeregency_safety_app/child/child_login_screen.dart';

// --- DATA MODEL ---
class ProfileItem {
  final String? item;
  final String? title;
  final IconData? icon;

  ProfileItem({this.item, this.title, this.icon});
}

// ============================================================================
// MAIN SETTINGS PAGE
// ============================================================================
class SettingsPage extends StatefulWidget {
const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static String? displayName;

  // --- CLEAN LIST (No Admin) ---
  List<ProfileItem> _infoItems = [
    ProfileItem(item: 'personal', title: 'Personal Information', icon: Icons.person_outline_rounded),
    ProfileItem(item: 'settings', title: 'Safety & App Settings', icon: Icons.settings_outlined),
    ProfileItem(
      item: displayName == null ? 'login' : "logout",
      title: displayName == null ? 'Login' : "Logout",
      icon: displayName == null ? Icons.login_rounded : Icons.logout_rounded
    ),
  ];

  @override
  void initState() {
    getName();
    super.initState();
  }

  Future<String?> getName() async {
    try {
      FirebaseAuth auth = await FirebaseAuth.instance;
      if (auth.currentUser == null) return null;

      var snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(auth.currentUser!.uid)
          .get();

      if (snapshot.exists) {
        setState(() {
          displayName = snapshot['name'];
          _updateList();
        });
      }
      return displayName;
    } catch (e) {
      print('Error getting display name: $e');
      return null;
    }
  }

  void _updateList() {
    _infoItems = [
      ProfileItem(item: 'personal', title: 'Personal Information', icon: Icons.person_outline_rounded),
      ProfileItem(item: 'settings', title: 'Safety & App Settings', icon: Icons.settings_outlined),
      ProfileItem(item: 'logout', title: "Logout", icon: Icons.logout_rounded),
    ];
  }

  void infoButtonOnTap(ProfileItem item) {
    switch (item.item) {
      case 'personal':
        if (displayName == null) {
          Fluttertoast.showToast(msg: "Please login first");
        } else {
          goTo(context, ProfilePage());
        }
        break;
      case 'settings':
        goTo(context, const SafetySettingsSubPage());
        break;
      case 'login':
        goTo(context, LoginScreen());
        break;
      case 'logout':
        logout();
        break;
    }
  }

  logout() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Confirm Logout", style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
              child: const Text("Logout", style: TextStyle(color: Colors.white)),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                setState(() {
                  displayName = null;
                  _updateList();
                });
                Navigator.pop(context);
                goTo(context, BottomPage());
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- GRADIENT BACKGROUND ---
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF0F5), 
              Color(0xFFF3E5F5), 
              Colors.white,
            ]
          )
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 35),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 5))]
                  ),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.purple.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 5)
                          ]
                        ),
                        child: const CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.purpleAccent,
                          child: Icon(Icons.person, size: 55, color: Colors.white),
                        ),
                      ), 
                      const SizedBox(height: 15),
                      Text(
                        displayName ?? "Guest User",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 5),
                      const Text("Manage your safety profile", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // LIST
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: _infoItems.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 15),
                    itemBuilder: (context, index) {
                      final item = _infoItems[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: Colors.purple.withValues(alpha: 0.05), blurRadius: 10)]
                        ),
                        child: ListTile(
                          onTap: () => infoButtonOnTap(item),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.purpleAccent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(item.icon, color: Colors.purpleAccent),
                          ),
                          title: Text(item.title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
                        ),
                      );
                    },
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

// ============================================================================
// SAFETY SETTINGS SUB-PAGE
// ============================================================================
class SafetySettingsSubPage extends StatefulWidget {
  const SafetySettingsSubPage({super.key});

  @override
  State<SafetySettingsSubPage> createState() => _SafetySettingsSubPageState();
}

class _SafetySettingsSubPageState extends State<SafetySettingsSubPage> {
  // VARIABLES
  bool _isVoiceEnabled = true;
  double _shakeSensitivity = 2.0;
  TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Load logic
  _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isVoiceEnabled = prefs.getBool('voiceEnabled') ?? true;
      _shakeSensitivity = prefs.getDouble('sensitivity') ?? 2.0;
      _messageController.text = prefs.getString('customMessage') ?? "HELP! I am in trouble!";
    });
  }

  // --- SAVE LOGIC ---
  _saveSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('voiceEnabled', _isVoiceEnabled);
    await prefs.setDouble('sensitivity', _shakeSensitivity);
    await prefs.setString('customMessage', _messageController.text);
    
    Fluttertoast.showToast(
      msg: "Settings Saved Successfully!",
      backgroundColor: Colors.green,
      textColor: Colors.white,
      gravity: ToastGravity.BOTTOM
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar( 
        title: const Text("Safety Settings", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Safety Configuration", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // 1. CUSTOM MESSAGE
            _buildSettingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Custom SOS Message", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      hintText: "Enter your emergency message...",
                      hintStyle: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // 2. SHAKE SLIDER
            _buildSettingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Shake Sensitivity", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        Text("${_shakeSensitivity.toStringAsFixed(1)} G", style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Slider(
                    value: _shakeSensitivity,
                    min: 1.0,
                    max: 5.0,
                    divisions: 8,
                    activeColor: Colors.purpleAccent,
                    label: _shakeSensitivity.toString(),
                    onChanged: (val) {
                      setState(() => _shakeSensitivity = val);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // 3. VOICE TOGGLE
            _buildSettingCard(
              child: SwitchListTile(
                title: const Text("Voice Assistant"),
                subtitle: const Text("Listen for 'Help' command"),
                secondary: const Icon(Icons.mic, color: Colors.purpleAccent),
                value: _isVoiceEnabled,
                activeTrackColor: Colors.purpleAccent,
                activeThumbColor: Colors.white,
                onChanged: (val) {
                  setState(() => _isVoiceEnabled = val);
                },
              ),
            ),

            const SizedBox(height: 30),

            // --- SAVE BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
                onPressed: _saveSettings,
                child: const Text("SAVE CHANGES", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- HELPER FUNCTION ---
  Widget _buildSettingCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        border: Border.all(color: Colors.grey[200]!)
      ),
      child: child,
    );
  }
}