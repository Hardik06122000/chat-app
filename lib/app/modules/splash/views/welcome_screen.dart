import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_image.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/modules/splash/views/role_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColor.primaryColor,
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        toolbarHeight: 20,
        elevation: 0,
      ),
      body: Container(
        width: size.width,
        decoration: const BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 30),
            _buildHeader(),
            _buildImage(size),
            _buildWelcomeText(),
            _buildDescriptionText(),
            _buildButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          "Greetings!",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade400,
          ),
        ),
        Text(
          "Let's have a look.",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade400,
          ),
        ),
      ],
    );
  }

  Widget _buildImage(Size size) {
    return Image.asset(ImageConst.welcome, height: size.height * 0.3);
  }

  Widget _buildWelcomeText() {
    return Column(
      children: const [
        Text(
          "Welcome to Tic Tac Toy",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        Text(
          "Organize. Prioritize. Achieve.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDescriptionText() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        "Stay focused and in control with a smarter way to manage your day.",
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildButton(BuildContext context) {
    return CommonButton(
      color: AppColor.primaryColor,
      text: AppConst.LetsBegin,
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const RoleScreen()),
        );
      },
      isLoader: false,
    );
  }
}
