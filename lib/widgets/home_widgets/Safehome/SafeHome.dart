import 'package:another_telephony/telephony.dart';
import 'package:emeregency_safety_app/db/db_services.dart';
import 'package:emeregency_safety_app/model/contactsm.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class SafeHome extends StatefulWidget {
  const SafeHome({super.key});

  @override
  State<SafeHome> createState() => _SafeHomeState();
}

class _SafeHomeState extends State<SafeHome> {
  bool _isSending = false; 
  final Telephony telephony = Telephony.instance;

  _sendLocationImmediately() async {
    setState(() => _isSending = true); 
    
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) {
      Fluttertoast.showToast(msg: "Location permission denied!");
      setState(() => _isSending = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      String address = "";
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        Placemark place = placemarks[0];
        address = "${place.name}, ${place.locality} ${place.postalCode}";
      } catch (e) {
        address = "Location Details not found";
      }

      List<TContact> contactList = await DatabaseHelper().getContactList();
      if (contactList.isEmpty) {
        Fluttertoast.showToast(msg: "No emergency contacts found!");
        setState(() => _isSending = false);
        return;
      }

      // --- FIXED GOOGLE MAPS LINK (NO 404 ERROR) ---
      // Standard Format: https://www.google.com/maps/search/?api=1&query=lat,long
      String lat = position.latitude.toString();
      String long = position.longitude.toString();
      String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=$lat,$long";
      
      String messageBody = "SOS! I am in trouble! Track my live location: $googleMapsUrl \nAddress: $address";

      if (await Permission.sms.request().isGranted) {
        for (var contact in contactList) {
          _sendHelpSms("${contact.number}", messageBody);
        }
        Fluttertoast.showToast(
          msg: "SOS Alert sent successfully!", 
          backgroundColor: Colors.green,
          textColor: Colors.white
        );
      } else {
        Fluttertoast.showToast(msg: "SMS Permission Denied");
      }

    } catch (e) {
      Fluttertoast.showToast(msg: "GPS Error: Turn on Location");
    } finally {
      if (mounted) setState(() => _isSending = false); 
    }
  }

  _sendHelpSms(String phoneNumber, String message) async {
    telephony.sendSms(
      to: phoneNumber,
      message: message,
      statusListener: (SendStatus status) {
        if (status != SendStatus.SENT) {
          debugPrint("SMS Failed to $phoneNumber");
        }
      },
    );
  }

  Future<bool> _handleLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (!_isSending) _sendLocationImmediately();
      },
      child: Container(
        height: 100,
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
              child: _isSending 
                ? const SizedBox(height: 25, width: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.emergency_share, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_isSending ? "SENDING ALERT..." : "SEND SOS LOCATION",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  const Text("Tap to notify emergency contacts",
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}