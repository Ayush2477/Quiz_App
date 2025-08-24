import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
            children: [
              SizedBox(
                height: double.infinity,
                width: double.infinity,
                child: Image.asset(
                  "assets/images/red_bg3.jpg",
                  fit: BoxFit.cover,
                ),
              ),

              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0), // Adjust blur level
                child: Container(
                  color: Colors.white.withAlpha(25), // Transparent overlay
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    SizedBox(height: 40,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text("SignOut from App", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),),
                        ElevatedButton(onPressed: () async{
                          await FirebaseAuth.instance.signOut();
                          Navigator.pushReplacementNamed(context, '/login');
                        }, child: Text("SignOut")),
                      ],
                    ),
                  ],
                ),
              ),
            ])
    );
  }
}
