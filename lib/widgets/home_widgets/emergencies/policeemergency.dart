import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';

class PoliceEmergency extends StatelessWidget {
  const PoliceEmergency({super.key});

  _callNumber(String number) async {
    await FlutterPhoneDirectCaller.callNumber(number);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, bottom: 5),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () => _callNumber('100'),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 180,
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)], // Royal Blue -> Violet
              ),
              // REMOVED: 'button: null' (This was the error)
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 10, top: 10,
                  // FIXED: Used withValues instead of withOpacity
                  child: Icon(Icons.local_police, size: 80, color: Colors.white.withValues(alpha: 0.15)),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              // FIXED: Used withValues
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.local_police, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "POLICE",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Text("Emergency Help", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 10),
                      Container(
                        height: 45,
                        width: double.infinity,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.call, color: Color(0xFF4A00E0), size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              "CALL 1-0-0",
                              style: TextStyle(color: Color(0xFF4A00E0), fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ), 
                      ),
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
}     