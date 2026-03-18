import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';

class FirebrigadeEmergency extends StatelessWidget {
  const FirebrigadeEmergency({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10.0, bottom: 5),
      child: Card(
        elevation: 5,
        // CHANGED: Smaller radius for a Rectangular look
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () => FlutterPhoneDirectCaller.callNumber('101'),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 180,
            width: MediaQuery.of(context).size.width * 0.7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), // Rectangular corners
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFFF512F), Color(0xFFDD2476)], // Orange -> Red
              ),
            ),
            child: Stack(
              children: [
                // Watermark moved to corner (Less intrusive)
                Positioned(
                  right: 10, 
                  top: 10,
                  child: Icon(
                    Icons.fire_truck, 
                    size: 80, // Smaller watermark
                    color: Colors.white.withOpacity(0.15)
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8), // Rectangular Box
                            ),
                            child: const Icon(Icons.fire_hydrant_alt, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "FIRE BRIGADE",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      
                      const Spacer(),

                      // Info
                      const Text(
                        "Emergency Help",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      
                      const SizedBox(height: 10),

                      // Rectangular Button
                      Container(
                        height: 45,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8), // Rectangular Button
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.call, color: Color(0xFFFF512F), size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              "CALL 1-0-1",
                              style: TextStyle(
                                color: Color(0xFFFF512F), 
                                fontWeight: FontWeight.bold,
                                fontSize: 16
                              ),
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