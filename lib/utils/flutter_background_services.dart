import 'dart:async';
import 'dart:ui';
import 'package:another_telephony/telephony.dart';
import 'package:emeregency_safety_app/db/db_services.dart';
import 'package:emeregency_safety_app/model/contactsm.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shake/shake.dart';
import 'package:vibration/vibration.dart';
import "package:flutter_tts/flutter_tts.dart";
// NEW: Import TTS

// Helper to send SMS
sendMessage(String messageBody) async {
  List<TContact> contactList = await DatabaseHelper().getContactList();
  if (contactList.isEmpty) {
    Fluttertoast.showToast(msg: "no number exist please add a number");
  } else {
    for (var i = 0; i < contactList.length; i++) {
      Telephony.backgroundInstance
          .sendSms(to: contactList[i].number, message: messageBody)
          .then((value) {
        Fluttertoast.showToast(msg: "message sent");
      });
    }
  }
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  AndroidNotificationChannel channel = const AndroidNotificationChannel(
    "script_academy",
    "Foreground Service",
    description: "This channel is used for important notifications.",
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await service.configure(
      iosConfiguration: IosConfiguration(),
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        isForegroundMode: true,
        autoStart: true,
        notificationChannelId: "script_academy",
        initialNotificationTitle: "Foreground Service",
        initialNotificationContent: "Initializing...",
        foregroundServiceNotificationId: 888,
      ));
  service.startService();
}

@pragma('vm-entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Position? currentPosition;

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  LocationSettings locationSettings = const LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 20,
  );

  Geolocator.getPositionStream(locationSettings: locationSettings)
      .listen((Position? position) {
    if (position != null) {
      currentPosition = position;
      print("Location updated: ${position.latitude}, ${position.longitude}");
      
      if (service is AndroidServiceInstance) {
        flutterLocalNotificationsPlugin.show(
          888,
          "Women Safety App",
          "Shake to SOS enabled. Lat: ${position.latitude}",
          const NotificationDetails(
            android: AndroidNotificationDetails(
              "script_academy",
              "Foreground Service",
              channelDescription: "Used for important notifications",
              icon: 'ic_bg_service_small',
              ongoing: true,
            ),
          ),
        );
      }
    }
  });

  ShakeDetector.autoStart(
    shakeThresholdGravity: 2.7, 
    shakeSlopTimeMS: 500,
    shakeCountResetTime: 3000,
    minimumShakeCount: 1,
    onPhoneShake: (_) { 
      if (currentPosition != null) {
         _handleShake(currentPosition!);
      } else {
        Fluttertoast.showToast(msg: "GPS location not found yet");
        // Optional: Speak warning if GPS is missing
        _speak("I cannot find your location yet.");
      }
    },
  );
}

// ---------------------------------------------------------
// NEW: Helper function to speak text
// ---------------------------------------------------------
Future<void> _speak(String text) async {
  FlutterTts flutterTts = FlutterTts();
  await flutterTts.setLanguage("en-US");
  await flutterTts.setPitch(1.0);
  await flutterTts.setSpeechRate(0.5); // Slower rate for clarity in emergency
  await flutterTts.speak(text);
}

void _handleShake(Position position) async {
  
  // 1. Speak IMMEDIATELY so the user knows it worked
  _speak("SOS alert sent. I am sending your location to your emergency contacts.");

  // 2. Vibration logic
  if (await Vibration.hasVibrator()) {
    if (await Vibration.hasCustomVibrationsSupport()) {
      Vibration.vibrate(duration: 1000);
    } else {
      Vibration.vibrate();
      await Future.delayed(const Duration(milliseconds: 500));
      Vibration.vibrate();
    }
  }

  // 3. Send SMS
  // FIXED: Standard Google Maps URL
  String messageBody = "HELP! I am in trouble. Track my location here: https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
  sendMessage(messageBody);
}