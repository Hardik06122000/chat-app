import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:chat_app/app/modules/user/views/chat/chat_screen.dart';
import 'package:chat_app/app/modules/user/views/group/group_chat_screen.dart';
import 'package:chat_app/app/modules/user/views/profile/user_profile_screen.dart';
import 'package:flutter/material.dart';

class UserLayoutScreen extends StatefulWidget {
  const UserLayoutScreen({super.key});

  @override
  State<UserLayoutScreen> createState() => _UserLayoutScreenState();
}

class _UserLayoutScreenState extends State<UserLayoutScreen> {
  final List<Widget> _screens = [
    ChatScreen(),
    GroupChatScreen(),
    UserProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        body: _screens[currentIndex],
        bottomNavigationBar: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: BottomNavigationBar(
              backgroundColor: AppColor.primaryColor,
              currentIndex: currentIndex,
              fixedColor: AppColor.white,
              unselectedItemColor: AppColor.white,
              selectedLabelStyle: TextStyle(color: AppColor.white),
              unselectedLabelStyle: TextStyle(color: AppColor.white),
              selectedFontSize: Responsive.isMobile(context) ? 12 : 14,
              unselectedFontSize: Responsive.isMobile(context) ? 12 : 14,
              iconSize: Responsive.isMobile(context) ? 24 : 28,
              onTap: (index) => setState(() => currentIndex = index),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 0 ? Icons.message : Icons.message_outlined,
                  ),
                  label: "Chat",
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 1
                        ? Icons.groups_2_rounded
                        : Icons.groups_2_outlined,
                  ),
                  label: "Group",
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    currentIndex == 2
                        ? Icons.account_circle_rounded
                        : Icons.account_circle_outlined,
                  ),
                  label: "Profile",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
