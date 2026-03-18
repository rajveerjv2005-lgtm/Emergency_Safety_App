import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// --- IMPORTS ---
import 'package:emeregency_safety_app/child/bottom_screens/add_contacts.dart';
import 'package:emeregency_safety_app/child/bottom_screens/chat_page.dart';
import 'package:emeregency_safety_app/child/bottom_screens/child_home_page.dart';
import 'package:emeregency_safety_app/profile_mode/settings.dart';
import 'package:emeregency_safety_app/components/fab_bar_bottom.dart';
import 'package:emeregency_safety_app/utils/voice_sos.dart'; 

class BottomPage extends StatefulWidget {
  const BottomPage({super.key});

  @override
  State<BottomPage> createState() => _BottomPageState();
}

class _BottomPageState extends State<BottomPage> {
  int currentIndex = 0;   
  
  // 🔒 FIXED: EXACTLY 4 PAGES (Matches the Bottom Bar)
  List<Widget> pages = [
    HomeScreen(),                // 0
    AddContactsPage(),           // 1
    CheckUserStatusBeforeChat(), // 2
    SettingsPage(),              // 3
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
          if (!didPop) SystemNavigator.pop(); 
        },
        child: DefaultTabController(
          initialIndex: currentIndex,
          length: pages.length,
          child: Scaffold(
              body: pages[currentIndex],

              // --- CENTER SOS BUTTON ---
              floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
              floatingActionButton: _buildSOSButton(), 

              // --- BOTTOM BAR ---
              bottomNavigationBar: FABBottomAppBar(
                centerItemText: "SOS", 
                color: Colors.grey,
                selectedColor: Colors.purpleAccent, 
                notchedShape: const CircularNotchedRectangle(),
                onTabSelected: onTapped,
                
                // ⚠️ CRITICAL: MUST BE EXACTLY 4 ITEMS
                items: [
                  FABBottomAppBarItem(iconData: Icons.home_rounded, text: "Home"),
                  FABBottomAppBarItem(iconData: Icons.contacts_rounded, text: "Contacts"),
                  // SOS Button sits here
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
          colors: [Color(0xFFFF512F), Color(0xFFDD2476)]
        ),
        border: Border.all(color: Colors.white, width: 4), 
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDD2476).withValues(alpha: 0.4),
            blurRadius: 15, offset: const Offset(0, 8)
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
              builder: (context) => const VoiceSosButton()
            );
        },
        child: const Icon(Icons.mic, color: Colors.white, size: 30),
      ),
    );
  }
}