import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MedicalInfoPage extends StatefulWidget {
  const MedicalInfoPage({super.key});

  @override
  State<MedicalInfoPage> createState() => _MedicalInfoPageState();
}

class _MedicalInfoPageState extends State<MedicalInfoPage> {
  // Controllers
  final _nameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _houseController = TextEditingController();
  final _diseaseController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load saved data when page opens
  _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('med_name') ?? "";
      _fatherNameController.text = prefs.getString('med_father') ?? "";
      _phoneController.text = prefs.getString('med_phone') ?? "";
      _houseController.text = prefs.getString('med_house') ?? "";
      _diseaseController.text = prefs.getString('med_disease') ?? "";
      _bloodGroupController.text = prefs.getString('med_blood') ?? "";
      _heightController.text = prefs.getString('med_height') ?? "";
      _weightController.text = prefs.getString('med_weight') ?? "";
    });
  }

  // Save data to phone memory
  _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('med_name', _nameController.text);
    await prefs.setString('med_father', _fatherNameController.text);
    await prefs.setString('med_phone', _phoneController.text);
    await prefs.setString('med_house', _houseController.text);
    await prefs.setString('med_disease', _diseaseController.text);
    await prefs.setString('med_blood', _bloodGroupController.text);
    await prefs.setString('med_height', _heightController.text);
    await prefs.setString('med_weight', _weightController.text);
    
    Fluttertoast.showToast(
      msg: "Medical Profile Saved Successfully!",
      backgroundColor: Colors.green,
      textColor: Colors.white
    );
    Navigator.pop(context); // Go back after saving
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medical & Personal Info"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Picture Icon
            Stack(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.pinkAccent,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle
                    ),
                    child: const Icon(Icons.edit, size: 20, color: Colors.grey),
                  ),
                )
              ],
            ),
            const SizedBox(height: 25),

            // Fields are ALWAYS editable now
            _buildTextField("Full Name", _nameController, Icons.person),
            _buildTextField("Father's Name", _fatherNameController, Icons.family_restroom),
            _buildTextField("Phone Number", _phoneController, Icons.phone, isNumber: true),
            _buildTextField("House No / Address", _houseController, Icons.home, maxLines: 2),
            _buildTextField("Any Existing Diseases?", _diseaseController, Icons.medical_services, maxLines: 2),
            
            Row(
              children: [
                Expanded(child: _buildTextField("Blood Group", _bloodGroupController, Icons.bloodtype)),
                const SizedBox(width: 10),
                Expanded(child: _buildTextField("Height (cm)", _heightController, Icons.height, isNumber: true)),
                const SizedBox(width: 10),
                Expanded(child: _buildTextField("Weight (kg)", _weightController, Icons.monitor_weight, isNumber: true)),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // Big Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("SAVE DETAILS", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.pinkAccent),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
    );
  }
}