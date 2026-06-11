import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parking_app/modules/splash/splash_controller.dart';


class SplashView extends StatelessWidget {

  SplashView({super.key});

  final controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0D47A1),
              Color(0xFF1976D2),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Column(
          children: [

            Spacer(),

            Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: Color(0xFFFFC107),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 15,
                    offset: Offset(0, 6),
                  )
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.local_parking,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 25),

            Text(
              "PARKING",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "Smart Parking Solution",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            Spacer(),

            Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: Text(
                "MANAGE YOUR VEHICLE EASILY",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}