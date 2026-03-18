import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

// --- WIDGET IMPORTS ---
import 'package:emeregency_safety_app/widgets/home_widgets/CustomeCarouel.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/Safehome/SafeHome.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergency.dart';
import 'package:emeregency_safety_app/widgets/live_safe.dart';
import 'package:emeregency_safety_app/child/bottom_screens/medical_info.dart';
import 'package:emeregency_safety_app/child/bottom_screens/review_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int qIndex = 0;
  String _currentCity = "Locating...";
  bool _locationPermissionGranted = false;

  List<String> quotes = [
    "We admire your strong personality.",
    "Above all, be the heroine of your life.",
    "You are stronger than you think.",
    "Safety is not just a priority, it is a value.",
    "Don't be afraid to be the full package.",
    "A strong woman stands up for herself."
  ];

  @override
  void initState() {
    super.initState();
    getRandomQuote();
    _checkPermission();
  }

  getRandomQuote() {
    setState(() {
      qIndex = Random().nextInt(quotes.length);
    });
  }

  _checkPermission() async {
    var status = await Permission.location.status;
    if (status.isGranted) {
      setState(() => _locationPermissionGranted = true);
      _getCurrentCity();
    } else {
      setState(() => _locationPermissionGranted = false);
    }
  }

  _requestPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      setState(() => _locationPermissionGranted = true);
      _getCurrentCity();
    }
  }

  void _getCurrentCity() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        setState(() {
          _currentCity = "${placemarks[0].locality}, ${placemarks[0].administrativeArea}";
        });
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error getting location");
    }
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
              Color(0xFFFFF0F5), // Lavender Blush
              Color(0xFFF3E5F5), // Light Purple
              Colors.white,      
            ]
          )
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: Column(
              children: [
                // --- 1. HEADER (Title & Profile) ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: getRandomQuote,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Emergency Safety", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, fontFamily: 'serif', color: Colors.purple)),
                            const SizedBox(height: 5),
                            Text(quotes[qIndex], style: TextStyle(fontSize: 13, color: Colors.grey[700], fontStyle: FontStyle.italic)),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MedicalInfoPage())),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5), width: 2),
                          boxShadow: [BoxShadow(color: Colors.purple.withValues(alpha: 0.2), blurRadius: 10)]
                        ),
                        child: const CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.purpleAccent,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                      ),
                    )
                  ],
                ),

                const SizedBox(height: 20),

                // --- SCROLLABLE CONTENT ---
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // 2. LOCATION BAR
                      _buildLocationCard(),
                      
                      const SizedBox(height: 20),

                      // 3. SEND LOCATION (SafeHome)
                      const SafeHome(), 
                      
                      const SizedBox(height: 30),
                      
                      // 4. EMERGENCY DIAL
                      _buildSectionHeader("Emergency Dial", "Active Help"),
                      const SizedBox(height: 10),
                      const Emergency(), 
                      
                      const SizedBox(height: 30),

                      // 5. REVIEW BANNER
                      _buildReviewBanner(),

                      const SizedBox(height: 30),

                      // 6. LEARN SECTION
                      _buildSectionHeader("Explore Your Power", "Learn"),
                      const SizedBox(height: 10),
                      CustomCarouel(), 
                      
                      const SizedBox(height: 30),

                      // 7. NEARBY PLACES
                      _buildSectionHeader("Live Safe", "Near You"),
                      const SizedBox(height: 10),
                      const LiveSafe(), 
                      
                      const SizedBox(height: 100), // Space for floating button
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGETS ---
  Widget _buildReviewBanner() {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewPage()));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.blue.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))
          ]
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Rate Safe Places", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 5),
                Text("Help others find safe zones", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const Icon(Icons.star_half_rounded, color: Colors.amber, size: 45)
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              height: 20, width: 4,
              decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(10))
            ),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: 0.5)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: Colors.purple.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
          child: Text(subtitle.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.purple)),
        )
      ],
    );
  }

  Widget _buildLocationCard() {
    return GestureDetector(
      onTap: () {
        if (!_locationPermissionGranted) _requestPermission();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.purple.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 5))],
          border: Border.all(color: Colors.white),
        ),
        child: Row(
          children: [
            Container(
              height: 50, width: 50,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Colors.deepPurpleAccent, Colors.purpleAccent], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: const Icon(Icons.location_on, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_locationPermissionGranted ? "Current Location" : "Location Disabled", style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(_locationPermissionGranted ? _currentCity : "Tap to enable", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Container(
              height: 10, width: 10,
              decoration: BoxDecoration(
                color: _locationPermissionGranted ? Colors.green : Colors.red,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: (_locationPermissionGranted ? Colors.green : Colors.red).withValues(alpha: 0.4), blurRadius: 5)]
              ),
            )
          ],
        ),
      ),
    );
  }
}