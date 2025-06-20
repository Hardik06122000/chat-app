import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_image.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/modules/auth/views/signin_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  String _selectedRole = "";

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final boxHeight = size.height * 0.2;

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              Image.asset(
                ImageConst.welcome,
                height: Utils.fullScreenHeight(context) * 0.3,
              ),
              const SizedBox(height: 20),
              const Text(
                "Choose your role",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text(
                "Tell us how you plan to use the app so we can tailor your experience.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: _buildRoleOption(
                      role: "Admin",
                      icon: FontAwesomeIcons.user,
                      isSelected: _selectedRole == "Admin",
                      onTap: () => _selectRole("Admin"),
                      boxHeight: boxHeight,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildRoleOption(
                      role: "User",
                      icon: FontAwesomeIcons.users,
                      isSelected: _selectedRole == "User",
                      onTap: () => _selectRole("User"),
                      boxHeight: boxHeight,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              CommonButton(
                color: AppColor.primaryColor,
                text: AppConst.GetStarted,
                onPressed: _onGetStartedPressed,
                isLoader: false,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _selectRole(String role) {
    setState(() {
      _selectedRole = role;
    });
  }

  void _onGetStartedPressed() {
    if (_selectedRole.isEmpty) {
      showSnackBar(context: context, message: "Please select a role");
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SignInScreen(rolename: _selectedRole),
        ),
      );
    }
  }

  Widget _buildRoleOption({
    required String role,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required double boxHeight,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: boxHeight,
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primaryColor : AppColor.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            if (!isSelected)
              const BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                spreadRadius: 5,
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: isSelected ? AppColor.white : AppColor.grey,
            ),
            const SizedBox(height: 15),
            Text(
              role,
              style: TextStyle(
                color: isSelected ? AppColor.white : AppColor.grey5,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
