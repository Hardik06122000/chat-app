import 'dart:io';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/modules/auth/views/signin_screen.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.black,
      appBar: AppBar(
        backgroundColor: AppColor.black,
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(0),
                    ),
                    backgroundColor: Colors.white,
                    title: Text("Tic Tac Toy"),
                    content: Text("Do You Want To Exit Game?"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SignInScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: Text(
                          "Exit",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          exit(0);
                        },
                        child: Text(
                          "Enter",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(Icons.more_horiz, color: AppColor.white, size: 30),
          ),
          SizedBox(width: 15),
        ],
      ),
      body: Center(
        child: Text(
          "This App is not\nSuppoted on\nyour mobile",
          textAlign: TextAlign.start,
          style: TextStyle(color: AppColor.white, fontSize: 30),
        ),
      ),
    );
  }
}
