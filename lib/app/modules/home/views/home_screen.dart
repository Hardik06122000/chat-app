import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List imageList = [
    "assets/Avatar1.png",
    "assets/Avatar2.png",
    "assets/Avatar3.png",
    "assets/Avatar4.png",
    "assets/Avatar2.png",
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("E-Chat"),
        actions: [IconButton(onPressed: () {}, icon: Icon(Icons.add))],
      ),
      body: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) {
          return ListTile(
            leading: CircleAvatar(child: Image.asset(imageList[index])),
            title: Text("David Wayne"),
            subtitle: Text("Thanks a bunch! Have a great day! 😊"),
            trailing: Column(
              children: [
                Text("10:25"),
                Container(
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Text("5", style: TextStyle(color: AppColor.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
