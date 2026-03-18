     import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emeregency_safety_app/parent/parent_home_screen.dart'
    show ParentHomeScreen;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:emeregency_safety_app/chat_module/chat_screen.dart';
import 'package:emeregency_safety_app/child/child_login_screen.dart';
import 'package:emeregency_safety_app/utils/constants.dart';

// 1. GATEKEEPER CLASS (Logic remains the same, just cleaner)
class CheckUserStatusBeforeChat extends StatelessWidget {
  const CheckUserStatusBeforeChat({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection("users")
                .where("id", isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasData && snap.data!.docs.isNotEmpty) {
                if (snap.data!.docs.first.data()['type'] == "parent") {
                  return ParentHomeScreen();
                } else {
                  return const ChatPage();
                }
              }
              return const SizedBox();
            },
          );
        } else {
          Fluttertoast.showToast(msg: 'Please login first');
          return LoginScreen();
        }
      },
    );
  }
}

// 2. CHAT PAGE (Redesigned UI)
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Modern Gradient Background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF0F5), // Lavender Blush
              Color(0xFFF3E5F5), // Light Purple
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Select Guardian",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'serif',
                        color: Colors.purple,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                    "Chat with your parents or guardians",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),

              // --- GUARDIAN LIST ---
              Expanded(
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('type', isEqualTo: 'parent')
                      .where(
                        'childEmail',
                        isEqualTo: FirebaseAuth.instance.currentUser!.email,
                      )
                      .snapshots(),
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<QuerySnapshot> snapshot,
                      ) {
                        if (!snapshot.hasData) {
                          return Center(
                            child: CircularProgressIndicator(
                              color: Colors.purpleAccent,
                            ),
                          );
                        }

                        if (snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline,
                                  size: 80,
                                  color: Colors.purple.withValues(alpha: 0.2),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "No Guardians Found",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                                const Text(
                                  "Ask your parent to add you.",
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (BuildContext context, int index) {
                            final d = snapshot.data!.docs[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.purple.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(10),
                                  onTap: () {
                                    goTo(
                                      context,
                                      ChatScreen(
                                        currentUserId: FirebaseAuth
                                            .instance
                                            .currentUser!
                                            .uid,
                                        friendId: d.id,
                                        friendName: d['name'],
                                      ),
                                    );
                                  },
                                  leading: CircleAvatar(
                                    radius: 28,
                                    backgroundColor: Colors.purpleAccent
                                        .withValues(alpha: 0.1),
                                    child: Text(
                                      d['name'][0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.purple,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    d['name'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    "Tap to start chatting",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withValues(
                                        alpha: 0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.chat,
                                      color: Colors.purpleAccent,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
