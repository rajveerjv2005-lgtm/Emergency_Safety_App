import 'package:flutter/material.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergencies/policeemergency.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergencies/nirbhayaemergency.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergencies/AmbulanceEmergency.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergencies/FirebrigadeEmergency.dart';
import 'package:emeregency_safety_app/widgets/home_widgets/emergencies/ArmyEmergency.dart';

class Emergency extends StatelessWidget {
  const Emergency({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 200, // Matches the new compact card height (180 + padding)
      child: ListView(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        children: [
          const PoliceEmergency(),
          const NirbhayaEmergency(),
           AmbulanceEmergency(),
           const FirebrigadeEmergency(),
           ArmyEmergency(),
        ],
      ),
    );
  }
}