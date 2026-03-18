import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sqflite/sqflite.dart';
import 'package:emeregency_safety_app/child/bottom_screens/contacts_page.dart';
import 'package:emeregency_safety_app/db/db_services.dart';
import 'package:emeregency_safety_app/model/contactsm.dart';

class AddContactsPage extends StatefulWidget {
  const AddContactsPage({super.key});

  @override
  State<AddContactsPage> createState() => _AddContactsPageState();
}

class _AddContactsPageState extends State<AddContactsPage> {
  DatabaseHelper databasehelper = DatabaseHelper();
  List<TContact>? contactList;
  int count = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      showList();
    });
  }

  void showList() {
    Future<Database> dbFuture = databasehelper.initializeDatabase();
    dbFuture.then((database) {
      Future<List<TContact>> contactListFuture = databasehelper.getContactList();
      contactListFuture.then((value) {
        setState(() {
          this.contactList = value;
          this.count = value.length;
        });
      });
    });
  }

  void deleteContact(TContact contact) async {
    int result = await databasehelper.deleteContact(contact.id);
    if (result != 0) {
      Fluttertoast.showToast(msg: "Contact removed successfully");
      showList();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (contactList == null) {
      contactList = [];
    }
    return Scaffold(
      // --- SAME GRADIENT AS HOME PAGE ---
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF0F5), // Lavender Blush
              Color(0xFFF3E5F5), // Light Purple
              Colors.white,      
            ]
          )
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- HEADER SECTION ---
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Trusted Contacts",
                          style: TextStyle(
                            fontSize: 26, 
                            fontWeight: FontWeight.bold, 
                            fontFamily: 'serif',
                            color: Colors.black87
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "$count Protected Contacts",
                          style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    // Add Button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.purpleAccent,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4)
                          )
                        ]
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.person_add, color: Colors.white),
                        onPressed: () async {
                          bool result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ContactsPage()));
                          if (result == true) {
                            showList();
                          }
                        },
                      ),
                    )
                  ],
                ),
              ),

              // --- CONTACT LIST ---
              Expanded(
                child: count == 0
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount: count,
                        itemBuilder: (BuildContext context, int index) {
                          return _buildContactCard(contactList![index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- MODERN CONTACT CARD ---
  Widget _buildContactCard(TContact contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          // Avatar with Initials
          Container(
            height: 50, width: 50,
            decoration: BoxDecoration(
              color: Colors.purpleAccent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                contact.name.isNotEmpty ? contact.name[0].toUpperCase() : "?",
                style: const TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.purple
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          
          // Name & Number
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold,
                    color: Colors.black87
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contact.number,
                  style: const TextStyle(
                    fontSize: 13, 
                    color: Colors.grey,
                    fontWeight: FontWeight.w500
                  ),
                ),
              ],
            ),
          ),

          // Actions (Call & Delete)
          Row(
            children: [
              IconButton(
                onPressed: () async {
                  await FlutterPhoneDirectCaller.callNumber(contact.number);
                },
                icon: const Icon(Icons.call, color: Colors.green),
                tooltip: "Call",
              ),
              IconButton(
                onPressed: () {
                  deleteContact(contact);
                },
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                tooltip: "Remove",
              ),
            ],
          )
        ],
      ),
    );
  }

  // --- EMPTY STATE (When no contacts exist) ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.supervised_user_circle_outlined, size: 100, color: Colors.purple.withValues(alpha: 0.2)),
          const SizedBox(height: 20),
          const Text(
            "No Trusted Contacts Yet",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54),
          ),
          const SizedBox(height: 10),
          const Text(
            "Add parents or friends to send SOS alerts.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}