import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// --- IMPORTS ---
import 'package:emeregency_safety_app/child/bottom_screens/add_contacts.dart';
import 'package:emeregency_safety_app/child/bottom_screens/chat_page.dart';
import 'package:emeregency_safety_app/child/bottom_screens/child_home_page.dart';
import 'package:emeregency_safety_app/profile_mode/settings.dart';
import 'package:emeregency_safety_app/components/fab_bar_bottom.dart';

// --- VOICE IMPORT ---
import 'package:emeregency_safety_app/utils/voice_sos.dart'; 

class BottomPage extends StatefulWidget {
  BottomPage({Key? key}) : super(key: key);

  @override
  State<BottomPage> createState() => _BottomPageState();
}

class _BottomPageState extends State<BottomPage> {
  int currentIndex = 0;
  
  // 4 Main Pages
  List<Widget> pages = [
    HomeScreen(),               // Index 0
    AddContactsPage(),          // Index 1
    CheckUserStatusBeforeChat(),// Index 2
    SettingsPage(),             // Index 3
  ];

  onTapped(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false, 
        onPopInvokedWithResult: (bool didPop, dynamic result) {
          if (!didPop) {
              SystemNavigator.pop(); 
          }
        },
        child: DefaultTabController(
          initialIndex: currentIndex,
          length: pages.length,
          child: Scaffold(
              // ====================================================
              // 🔒 FIX: ISSE BUTTON STATIC RAHEGA (KEYBOARD SE UPAR NAHI JAYEGA)
              // ====================================================
              resizeToAvoidBottomInset: false, 
              // ====================================================

              body: pages[currentIndex],

              floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
              floatingActionButton: _buildSOSButton(), 

              bottomNavigationBar: FABBottomAppBar(
                centerItemText: "SOS", 
                color: Colors.grey, 
                selectedColor: Colors.purpleAccent, 
                notchedShape: const CircularNotchedRectangle(),
                onTabSelected: onTapped,
                items: [
                  FABBottomAppBarItem(iconData: Icons.home_rounded, text: "Home"),
                  FABBottomAppBarItem(iconData: Icons.contacts_rounded, text: "Contacts"),
                  FABBottomAppBarItem(iconData: Icons.chat_bubble_rounded, text: "Chat"),
                  FABBottomAppBarItem(iconData: Icons.settings_rounded, text: "Settings"),
                ],
              )),
        ));
  }

  Widget _buildSOSButton() {
    return Container(
      margin: const EdgeInsets.only(top: 10), 
      height: 64, 
      width: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF512F), 
            Color(0xFFDD2476), 
          ]
        ),
        border: Border.all(color: Colors.white, width: 4), 
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDD2476).withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          )
        ]
      ),
      child: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () {
             showModalBottomSheet(
              context: context, 
              showDragHandle: true,
              isScrollControlled: true,
              backgroundColor: Colors.transparent, 
              builder: (context) {
                  return const VoiceSosButton();
              }
            );
        },
        child: const Icon(Icons.mic, color: Colors.white, size: 30),
      ),
    );
  }
}