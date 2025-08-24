import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:quiz_app/Screens/quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? currentUser;
  Map<String, dynamic>? userData;
  bool isLoading = true;

  var imageList = [
    "assets/images/calculator.png",
    "assets/images/entertainment.png",
    "assets/images/food.png",
    "assets/images/science.png",
    "assets/images/music.png",
    "assets/images/games.png",
  ];

  var category = ["Maths", "Films", "Food", "Science", "Music", "Games"];

  var categoryId = ["19", "11", "9", "17", "12", "15"];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid);
      final userDoc = await userRef.get();

      if (userDoc.exists) {
        userData = userDoc.data();
      } else {
        // If no Firestore data is found, fallback to FirebaseAuth user info
        userData = {
          'name': currentUser!.displayName ?? 'No Name',
          'email': currentUser!.email ?? 'No Email',
          'uid': currentUser!.uid,
        };
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset("assets/images/red_bg3.jpg", fit: BoxFit.cover),
          ),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            // Adjust blur level
            child: Container(
              color: Colors.white.withAlpha(25) // Transparent overlay
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child:
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : Column(
                        children: [
                          buildProfileCard(),
                          SizedBox(height: 20),
                          buildGrid(),
                        ],
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProfileCard() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 50.0),
          child: Card(
            elevation: 5,
            shadowColor: Colors.black,
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 200,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: InkWell(
                        onTap: (){
                          Navigator.pushNamed(context, '/setting');
                        },
                          child: Icon(Icons.settings)
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Hello, ',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: Colors.red,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            userData?['name'] ?? 'User',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.normal,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Divider(),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          'Email: ',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Colors.red,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            userData?['email'] ?? '',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 40.0),
          child: CircleAvatar(
            radius: 50,
            child: Image.asset("assets/images/icon2.png"),
          ),
        ),
      ],
    );
  }

  Widget buildGrid() {
    return Expanded(
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => QuizScreen(
                        categoryId: categoryId[index],
                        category: category[index],
                        userId: currentUser?.uid ?? '',
                      ),
                ),
              );
            },
            child: Card(
              elevation: 5,
              shadowColor: Colors.black,
              color: Colors.white,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset(imageList[index], fit: BoxFit.contain),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      category[index],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
