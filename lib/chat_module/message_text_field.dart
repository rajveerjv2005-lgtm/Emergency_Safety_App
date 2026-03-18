import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart'; // Keep this for GPS
// REMOVED: geocoding import (not needed for link)
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class MessageTextField extends StatefulWidget {
  final String currentId;
  final String friendId;

  const MessageTextField({
    super.key,
    required this.currentId,
    required this.friendId,
  });

  @override
  State<MessageTextField> createState() => _MessageTextFieldState();
}

class _MessageTextFieldState extends State<MessageTextField> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  // --- 1. IMAGE PICKER & UPLOAD ---
  Future getImage(ImageSource source) async {
    ImagePicker picker = ImagePicker();
    await picker.pickImage(source: source).then((XFile? xFile) {
      if (xFile != null) {
        uploadImage(File(xFile.path));
      }
    });
  }

  Future uploadImage(File imageFile) async {
    setState(() => _isLoading = true);
    String fileName = const Uuid().v1();
    
    try {
      var ref = FirebaseStorage.instance.ref().child('images').child("$fileName.jpg");
      var uploadTask = await ref.putFile(imageFile);
      String imageUrl = await uploadTask.ref.getDownloadURL();
      
      // Send as 'img' type
      await sendMessage(imageUrl, 'img');
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "Image upload failed.");
    }
  }

  // --- 2. LOCATION (LINK ONLY) ---
  Future _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Fluttertoast.showToast(msg: "Location services disabled");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Fluttertoast.showToast(msg: "Permission denied");
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high)
      );
      
      // Create a direct Google Maps link
      String link = "http://googleusercontent.com/maps.google.com/maps?q=${position.latitude},${position.longitude}";
      
      sendMessage("Shared Location: $link", 'link');
      
    } catch (e) {
      Fluttertoast.showToast(msg: "Error getting location");
    }
  }

  // --- 3. SEND MESSAGE ---
  sendMessage(String message, String type) async {
    if (message.trim().isEmpty) return;

    Map<String, dynamic> msgData = {
      'senderId': widget.currentId,
      'receiverId': widget.friendId,
      'message': message,
      'type': type,
      'date': DateTime.now(),
    };

    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentId)
        .collection('messages')
        .doc(widget.friendId)
        .collection('chats')
        .add(msgData);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.friendId)
        .collection('messages')
        .doc(widget.currentId)
        .collection('chats')
        .add(msgData);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            // ATTACHMENT BUTTON
            IconButton(
              onPressed: () {
                showModalBottomSheet(
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder: (context) => bottomSheet(),
                );
              },
              icon: const Icon(Icons.add_circle, color: Colors.purpleAccent, size: 30),
            ),
            
            // TEXT FIELD
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.grey[300]!)
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey)
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 8),

            // SEND BUTTON
            GestureDetector(
              onTap: () {
                sendMessage(_controller.text, 'text');
                _controller.clear();
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.purpleAccent,
                ),
                child: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget bottomSheet() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildIconOption(Icons.location_on, "Location", Colors.green, () {
                Navigator.pop(context);
                _getCurrentLocation();
              }),
              _buildIconOption(Icons.camera_alt, "Camera", Colors.pink, () {
                Navigator.pop(context);
                getImage(ImageSource.camera);
              }),
              _buildIconOption(Icons.photo, "Gallery", Colors.purple, () {
                Navigator.pop(context);
                getImage(ImageSource.gallery);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            // FIXED: Updated to withValues
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
        ],
      ),
    );
  }
}