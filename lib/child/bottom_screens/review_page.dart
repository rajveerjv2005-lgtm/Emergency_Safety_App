import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  TextEditingController locationC = TextEditingController();
  TextEditingController viewsC = TextEditingController();
  bool isSaving = false;
  double ratings = 3.0; // Default rating

  // --- MODERN POPUP FORM ---
  showAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Rate Safe Place", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(locationC, "Location Name", Icons.location_on),
              const SizedBox(height: 10),
              _buildTextField(viewsC, "Your Experience", Icons.comment, maxLines: 3),
              const SizedBox(height: 15),
              const Text("Safety Rating", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 5),
              RatingBar.builder(
                initialRating: ratings,
                minRating: 1,
                direction: Axis.horizontal,
                itemCount: 5,
                itemSize: 30,
                unratedColor: Colors.grey.shade300,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  setState(() => ratings = rating);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (locationC.text.isEmpty || viewsC.text.isEmpty) {
                  Fluttertoast.showToast(msg: "Please fill all fields");
                  return;
                }
                saveReview();
                Navigator.pop(context);
              },
              child: const Text("Submit Review", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // --- SAVE LOGIC ---
  saveReview() async {
    setState(() => isSaving = true);
    await FirebaseFirestore.instance.collection('reviews').add({
      'location': locationC.text,
      'views': viewsC.text,
      "ratings": ratings,
      "timestamp": FieldValue.serverTimestamp() // Optional: sort by date
    }).then((value) {
      setState(() {
        isSaving = false;
        locationC.clear();
        viewsC.clear();
        ratings = 3.0;
        Fluttertoast.showToast(msg: 'Review posted successfully!');
      });
    });
  }

  // --- HELPER: TEXT FIELD ---
  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.purpleAccent),
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "Safety Reviews",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'serif', color: Colors.purple),
                ),
              ),

              // --- LIST ---
              Expanded(
                child: StreamBuilder(
                  stream: FirebaseFirestore.instance.collection('reviews').snapshots(),
                  builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.purpleAccent));
                    if (snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rate_review_outlined, size: 80, color: Colors.purple.withOpacity(0.2)),
                            const SizedBox(height: 10),
                            const Text("No Reviews Yet", style: TextStyle(color: Colors.grey, fontSize: 18)),
                            const Text("Be the first to review a location!", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        final data = snapshot.data!.docs[index];
                        return _buildReviewCard(data);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      
      // --- MODERN FAB ---
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.purpleAccent,
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text("Write Review", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => showAlert(context),
      ),
    );
  }

  // --- MODERN REVIEW CARD ---
  Widget _buildReviewCard(QueryDocumentSnapshot data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 5),
                  Text(
                    data['location'],
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text("${data['ratings']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          Text(
            data['views'],
            style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4),
          ),
        ],
      ),
    );
  }
}