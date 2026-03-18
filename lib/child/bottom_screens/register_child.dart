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
  
  // 4 Pages (SOS Button is in the middle)
  List<Widget> pages = [
    HomeScreen(),
    AddContactsPage(),
    CheckUserStatusBeforeChat(),
    SettingsPage(),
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
              body: pages[currentIndex],

              // ====================================================
              // ✨ MODERN GRADIENT SOS BUTTON
              // ====================================================
              floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
              floatingActionButton: Container(
                margin: const EdgeInsets.only(top: 10), 
                height: 64, 
                width: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // BEAUTIFUL GRADIENT (Matches the modern aesthetic)
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFF512F), // Bright Orange-Red
                      Color(0xFFDD2476), // Deep Pink-Red
                    ]
                  ),
                  // White Border Ring
                  border: Border.all(color: Colors.white, width: 4), 
                  // Glowing Shadow
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDD2476).withValues(alpha: 0.4),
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
              ),
              // ====================================================

              bottomNavigationBar: FABBottomAppBar(
                centerItemText: "SOS", 
                color: Colors.grey,
                // CHANGED: Purple to match your Home Page headers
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
}