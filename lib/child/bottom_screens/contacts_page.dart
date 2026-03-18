// 1. IMPORT CHANGED: Replaced 'contacts_service' with 'flutter_contacts'
import 'package:flutter_contacts/flutter_contacts.dart';
// import 'dart:typed_data'; // 2. IMPORT ADDED: Needed for contact.photo
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
// 'permission_handler' is no longer needed, as flutter_contacts handles its own permissions.
 //import 'package:permission_handler/permission_handler.dart'; 
import 'package:emeregency_safety_app/db/db_services.dart';
import 'package:emeregency_safety_app/model/contactsm.dart';
import 'package:emeregency_safety_app/utils/constants.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({Key? key}) : super(key: key);

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  // These lists now hold the Contact model from 'flutter_contacts'
  List<Contact> contacts = [];
  List<Contact> contactsFiltered = [];
  DatabaseHelper _databaseHelper = DatabaseHelper();

  TextEditingController searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    askPermissions();
  }

  String flattenPhoneNumber(String phoneStr) {
    return phoneStr.replaceAllMapped(RegExp(r'^(\+)|\D'), (Match m) {
      return m[0] == "+" ? "+" : "";
    });
  }

  // 3. LOGIC UPDATED: Refactored to work with the new Contact model
  filterContact() {
    List<Contact> _contacts = [];
    _contacts.addAll(contacts);
    if (searchController.text.isNotEmpty) {
      _contacts.retainWhere((contact) {
        String searchTerm = searchController.text.toLowerCase();
        String searchTermFlattren = flattenPhoneNumber(searchTerm);

        // Check name
        if (contact.displayName.toLowerCase().contains(searchTerm)) {
          return true;
        }

        // Check phone (if search term is a number)
        if (searchTermFlattren.isNotEmpty) {
          for (var phone in contact.phones) {
            String phnFLattered = flattenPhoneNumber(phone.number);
            if (phnFLattered.contains(searchTermFlattren)) {
              return true;
            }
          }
        }
        return false;
      });
    }
    setState(() {
      contactsFiltered = _contacts;
    });
  }

  // 4. PERMISSIONS UPDATED: Simplified to use flutter_contacts's built-in request
  Future<void> askPermissions() async {
    // flutter_contacts handles its own permission request
    if (await FlutterContacts.requestPermission()) {
      getAllContacts(); // Permission granted
      searchController.addListener(() {
        filterContact();
      });
    } else {
      // Permission denied
      dialogueBox(context, "Access to the contacts denied by the user");
    }
  }

  // (Removed handInvaliedPermissions and getContactsPermissions as they are no longer needed)

  // 5. DATA FETCHING UPDATED: Switched to FlutterContacts.getContacts
  getAllContacts() async {
    // 'withProperties: true' gets phone numbers
    // 'withPhoto: true' gets the avatar
    List<Contact> _contacts =
        await FlutterContacts.getContacts(withProperties: true, withPhoto: true);
    setState(() {
      contacts = _contacts;
    });
  }

  // Helper to get initials (the new package doesn't have an .initials() method)
  String getInitials(Contact contact) {
    if (contact.displayName.isEmpty) {
      return "?";
    }
    return contact.displayName[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    bool isSearchIng = searchController.text.isNotEmpty;
    bool listItemExit = (contactsFiltered.length > 0 || contacts.length > 0);
    return Scaffold(
      body: contacts.length == 0
          ? Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      autofocus: true,
                      controller: searchController,
                      decoration: InputDecoration(
                          labelText: "search sontact",
                          prefixIcon: Icon(Icons.search)),
                    ),
                  ),
                  listItemExit == true
                      ? Expanded(
                          child: ListView.builder(
                            itemCount: isSearchIng == true
                                ? contactsFiltered.length
                                : contacts.length,
                            itemBuilder: (BuildContext context, int index) {
                              Contact contact = isSearchIng == true
                                  ? contactsFiltered[index]
                                  : contacts[index];
                              
                              // 6. UI UPDATED: Changed to use the new model properties
                              return ListTile(
                                title: Text(contact.displayName), // 'displayName' is non-null
                                // subtitle:Text(contact.phones.first.number) , // Example if you want to show number
                                
                                // 'avatar' is now 'photo' and is a Uint8List?
                                leading: (contact.photo != null)
                                    ? CircleAvatar(
                                        backgroundColor: kColorRed,
                                        backgroundImage:
                                            MemoryImage(contact.photo!),
                                      )
                                    : CircleAvatar(
                                        backgroundColor: kColorRed,
                                        child: Text(getInitials(contact)), // Use helper
                                      ),
                                onTap: () {
                                  // 'phones' is now a List<Phone>
                                  if (contact.phones.length > 0) {
                                    // 'value' is now 'number'
                                    final String phoneNum =
                                        contact.phones.first.number;
                                    final String name = contact.displayName;
                                    _addContact(TContact(phoneNum, name));
                                  } else {
                                    Fluttertoast.showToast(
                                        msg:
                                            "Oops! phone number of this contact does exist");
                                  }
                                },
                              );
                            },
                          ),
                        )
                      : Container(
                          child: Text("searching"),
                        ),
                ],
              ),
            ),
    );
  }

  void _addContact(TContact newContact) async {
    int result = await _databaseHelper.insertContact(newContact);
    if (result != 0) {
      Fluttertoast.showToast(msg: "contact added successfully");
    } else {
      Fluttertoast.showToast(msg: "Failed to add contacts");
    }
    Navigator.of(context).pop(true);
  }
}