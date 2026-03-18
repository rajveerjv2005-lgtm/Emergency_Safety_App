import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:another_telephony/telephony.dart';
import 'package:emeregency_safety_app/db/db_services.dart';
import 'package:emeregency_safety_app/model/contactsm.dart';
import 'package:geolocator/geolocator.dart';

class VoiceSosButton extends StatefulWidget {
  const VoiceSosButton({super.key});

  @override
  State<VoiceSosButton> createState() => _VoiceSosButtonState();
}

class _VoiceSosButtonState extends State<VoiceSosButton> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Press the button and speak";
  double _soundLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) => print('onStatus: $val'),
        onError: (val) => print('onError: $val'),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            _text = val.recognizedWords;
            if (_text.toLowerCase().contains("help") || _text.toLowerCase().contains("bachao")) {
              _sendSOS();
            }
          }),
          onSoundLevelChange: (level) => setState(() => _soundLevel = level),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _sendSOS() async {
    List<TContact> contactList = await DatabaseHelper().getContactList();
    Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
    
    String mapLink = "http://googleusercontent.com/maps.google.com/4${position.latitude},${position.longitude}";
    String messageBody = "VOICE SOS! I am in trouble. Track me: $mapLink";

    for (var contact in contactList) {
      Telephony.instance.sendSms(to: contact.number, message: messageBody);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("SOS Alert Sent!"), backgroundColor: Colors.green)
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_isListening ? "Listening... Speak Now!" : "Tap to Speak",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _listen,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: _isListening ? Colors.red : Colors.grey,
              child: Icon(_isListening ? Icons.mic : Icons.mic_off, color: Colors.white, size: 40),
            ),
          ),
          const SizedBox(height: 20),
          if (_isListening)
            LinearProgressIndicator(value: (_soundLevel + 2) / 12, color: Colors.redAccent),
          const SizedBox(height: 10),
          Text("Heard: \"$_text\"", style: const TextStyle(fontStyle: FontStyle.italic)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}