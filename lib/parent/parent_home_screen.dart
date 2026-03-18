import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emeregency_safety_app/chat_module/chat_screen.dart';
import 'package:emeregency_safety_app/utils/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ParentHomeScreen extends StatelessWidget {
  const ParentHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String? currentUserEmail = FirebaseAuth.instance.currentUser?.email;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF0F5), Color(0xFFF3E5F5), Colors.white],
          )
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Select Child",
                      style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'serif', color: Colors.purple
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text("Chat with your children", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('type', isEqualTo: 'child')
                      .where('guardiantEmail', isEqualTo: currentUserEmail) 
                      .snapshots(),
                  builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator(color: Colors.purpleAccent));
                    }
                    
                    if (snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.child_care, size: 80, color: Colors.purple.withValues(alpha: 0.2)),
                            const SizedBox(height: 20),
                            const Text("No Children Found", style: TextStyle(fontSize: 18, color: Colors.grey)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (BuildContext context, int index) {
                        final d = snapshot.data!.docs[index];
                        
                        // --- SAFE DATA HANDLING ---
                        // We convert the data to a Map to check if fields exist safely
                        Map<String, dynamic> data = d.data() as Map<String, dynamic>;
                        
                        String name = data.containsKey('name') ? data['name'] : 'Unknown';
                        String subtitleInfo = "No contact info";
                        
                        // Check if 'email' exists, otherwise try 'phone', otherwise default
                        if (data.containsKey('email') && data['email'] != null) {
                          subtitleInfo = data['email'];
                        } else if (data.containsKey('phone') && data['phone'] != null) {
                          subtitleInfo = data['phone'];
                        }
                        // ---------------------------

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 15.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purple.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4)
                                )
                              ]
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              onTap: () {
                                goTo(
                                  context,
                                  ChatScreen(
                                    currentUserId: FirebaseAuth.instance.currentUser!.uid,
                                    friendId: d.id,
                                    friendName: name
                                  )
                                );
                              },
                              leading: CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.purpleAccent.withValues(alpha: 0.1),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : "?",
                                  style: const TextStyle(
                                    color: Colors.purple, 
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20
                                  ),
                                ),
                              ),
                              title: Text(
                                name,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              subtitle: Text(
                                subtitleInfo,
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 18),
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