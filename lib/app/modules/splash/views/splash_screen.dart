import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_image.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:chat_app/app/modules/auth/services/auth_services.dart';
import 'package:chat_app/app/modules/auth/views/signin_screen.dart';
import 'package:chat_app/app/modules/splash/views/role_screen.dart';
import 'package:chat_app/app/modules/splash/views/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    _navigateAfterDelay();
    super.initState();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    userToken = await TokenStorage.getToken();
    roleId = await TokenStorage.getRole();
    final prefs = await SharedPreferences.getInstance();
    final isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

    if (isFirstLaunch) {
      await prefs.setBool('isFirstLaunch', false);
      _navigateTo(const WelcomeScreen());
      return;
    }

    if (roleId == "Admin") {
      _navigateTo(SignInScreen(rolename: roleId!));
    } else if (roleId == "User") {
      _navigateTo(SignInScreen(rolename: roleId!));
    } else {
      _navigateTo(const RoleScreen());
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.black,
      body: Center(
        child: Image.asset(
          ImageConst.logo,
          height: Responsive.isMobile(context)
              ? Utils.fullScreenHeight(context) * 0.2
              : Utils.fullScreenHeight(context) * 0.3,
        ),
      ),
    );
  }
}
