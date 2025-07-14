import 'dart:developer';

import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/core/services/device_info_services.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/modules/auth/provider/auth_provider.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:chat_app/app/modules/game/views/tic_tac_toy_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = true;
  bool rememberMe = false;

  @override
  void initState() {
    _loadCredentials();
    fetchDeviceInfo();
    super.initState();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final savedPassword = prefs.getString('saved_password');
    final remember = prefs.getBool('remember_me') ?? false;

    if (remember && savedEmail != null && savedPassword != null) {
      setState(() {
        usernameController.text = savedEmail;
        passwordController.text = savedPassword;
        rememberMe = remember;
      });
    }
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString('saved_email', usernameController.text);
      await prefs.setString('saved_password', passwordController.text);
      await prefs.setBool('remember_me', true);
    } else {
      await prefs.remove('saved_email');
      await prefs.setBool('remember_me', false);
    }
  }

  void fetchDeviceInfo() async {
    final deviceData = await getDeviceDetails();
    log("Device Info: $deviceData");
  }

  void _onSignIn() async {
    if (_formKey.currentState!.validate()) {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      log("FCM Token :- ${fcmToken}");
      FocusScope.of(context).unfocus();
      _saveCredentials();
      if (passwordController.text == "111111") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => TicTacToeScreen()),
        );
      } else {
        Provider.of<AuthProvider>(context, listen: false).signInUser(
          context: context,
          email: usernameController.text,
          password: passwordController.text,
          fcmToken: fcmToken.toString(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final screenHeight = Utils.fullScreenHeight(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        toolbarHeight: screenHeight * 0.15,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            "Login",
            style: TextStyle(color: AppColor.white, fontSize: 35),
          ),
        ),
      ),
      body: Container(
        color: AppColor.white,
        width: Utils.fullScreenWidth(context),
        height: screenHeight,
        padding: EdgeInsets.only(
          left: isMobile ? 20 : 32,
          right: isMobile ? 20 : 32,
          top: isMobile ? 20 : 32,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _spacer(isMobile ? 35 : 40),
                _buildGreetingText(),
                _spacer(30),
                // Username Filed
                _buildTextField(
                  controller: usernameController,
                  hintText: AppConst.EnterYourUsername,
                  icon: Icons.email_outlined,
                  isMobile: isMobile,
                  isPassword: false,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Username is required";
                    }
                    return null;
                  },
                ),
                _spacer(30),
                // Password Filed
                _buildTextField(
                  controller: passwordController,
                  hintText: AppConst.EnterYourPassword,
                  icon: Icons.lock_outline_rounded,
                  isMobile: isMobile,
                  isPassword: true,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Password is required";
                    } else if (value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                _spacer(20),
                _buildRememberMeRow(),
                _spacer(30),
                Opacity(
                  opacity: authProvider.isLoading ? 0.5 : 1,
                  child: IgnorePointer(
                    ignoring: authProvider.isLoading,
                    child: CommonButton(
                      color: AppColor.primaryColor,
                      isLoader: authProvider.isLoading,
                      text: AppConst.SignIn,
                      onPressed: _onSignIn,
                    ),
                  ),
                ),
                _spacer(screenHeight * (isMobile ? 0.03 : 0.05)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool isMobile,
    required bool isPassword,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? isPasswordVisible : false,
      style: TextStyle(fontSize: isMobile ? 16 : 18),
      validator: validator,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.only(top: isMobile ? 12 : 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        prefixIcon: Icon(icon, size: isMobile ? 20 : 24),
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColor.grey4,
          fontSize: isMobile ? 14 : 16,
        ),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                  size: isMobile ? 20 : 24,
                ),
                onPressed: () =>
                    setState(() => isPasswordVisible = !isPasswordVisible),
              )
            : null,
      ),
    );
  }

  Widget _buildGreetingText() => Text(
    "Welcome back!",
    style: TextStyle(
      fontSize: 30,
      color: AppColor.cyan,
      fontWeight: FontWeight.bold,
    ),
  );

  Widget _buildRememberMeRow() => Row(
    children: [
      Row(
        children: [
          Checkbox(
            activeColor: AppColor.primaryColor,
            value: rememberMe,
            onChanged: (value) => setState(() => rememberMe = value ?? false),
          ),
          const Text("Remember Me"),
        ],
      ),
    ],
  );

  Widget _spacer(double height) => SizedBox(height: height);
}
