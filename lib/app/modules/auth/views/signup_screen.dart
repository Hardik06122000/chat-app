// import 'dart:developer';

// import 'package:chat_app/app/core/constants/app_color.dart';
// import 'package:chat_app/app/core/constants/app_string.dart';
// import 'package:chat_app/app/core/utils/utilsz.dart';
// import 'package:chat_app/app/data/preferences/shared_data.dart';
// import 'package:chat_app/app/data/repositories/auth_repositories.dart';
// import 'package:chat_app/app/widgets/responsive_page.dart';
// import 'package:chat_app/app/screens/signin_screen.dart';
// import 'package:chat_app/app/screens/users/home_screen.dart';
// import 'package:chat_app/app/widgets/common_button.dart';
// import 'package:chat_app/app/widgets/common_snackbar.dart';
// import 'package:flutter/material.dart';

// class SignUpScreen extends StatefulWidget {
//   const SignUpScreen({super.key});

//   @override
//   State<SignUpScreen> createState() => _SignUpScreenState();
// }

// class _SignUpScreenState extends State<SignUpScreen> {
//   final authService = AuthService();

//   final usernameController = TextEditingController();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final rePasswordController = TextEditingController();

//   final _formKey = GlobalKey<FormState>();

//   bool _isLoading = false;
//   bool isVisible = true;
//   bool isReVisible = true;

//   @override
//   void dispose() {
//     usernameController.dispose();
//     emailController.dispose();
//     passwordController.dispose();
//     rePasswordController.dispose();
//     super.dispose();
//   }

//   void _onSignUp() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);
//       try {
//         final user = await authService.signUpAdmin(
//           usernameController.text,
//           emailController.text,
//           passwordController.text,
//         );

//         log("Signup User Email: ${user!.email}");
//         log("Signup User Display Name: ${user.displayName}");
//         log("Signup User Uid: ${user.uid}");
//         log("Signup User Verifiled: ${user.emailVerified}");

//         TokenStorage.saveRole("Admin");

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomeScreen(role: "Admin")),
//         );
//       } catch (e) {
//         showSnackBar(context: context, message: e.toString());
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = Responsive.isMobile(context);
//     final screenHeight = Utils.fullScreenHeight(context);

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColor.primaryColor,
//         toolbarHeight: screenHeight * 0.15,
//         title: Padding(
//           padding: EdgeInsets.only(left: 12),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Login",
//                 style: TextStyle(color: AppColor.white, fontSize: 35),
//               ),
//               OutlinedButton(
//                 onPressed: () {
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(builder: (_) => const SignInScreen()),
//                   );
//                 },
//                 style: ButtonStyle(
//                   backgroundColor: WidgetStateProperty.all(AppColor.white),
//                 ),
//                 child: Text("Login", style: TextStyle(fontSize: 18)),
//               ),
//             ],
//           ),
//         ),
//       ),
//       body: Container(
//         color: AppColor.white,
//         width: Utils.fullScreenWidth(context),
//         height: screenHeight,
//         padding: EdgeInsets.only(
//           left: isMobile ? 20 : 32,
//           right: isMobile ? 20 : 32,
//           top: isMobile ? 20 : 32,
//         ),
//         child: SingleChildScrollView(
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 _spacer(isMobile ? 35 : 40),
//                 _buildGreetingText(),
//                 _spacer(isMobile ? 20 : 40),
//                 Text(
//                   AppConst.SignUpDesc,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: AppColor.grey5),
//                 ),
//                 _spacer(isMobile ? 30 : 30),
//                 // Username Filed
//                 _buildTextField(
//                   controller: usernameController,
//                   hintText: AppConst.EnterYourName,
//                   icon: Icons.person,
//                   isMobile: isMobile,
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return "Username is required";
//                     }
//                     return null;
//                   },
//                 ),
//                 _spacer(isMobile ? 20 : 30),
//                 // Email Filed
//                 _buildTextField(
//                   controller: emailController,
//                   hintText: AppConst.EnterYourMail,
//                   icon: Icons.email_outlined,
//                   isMobile: isMobile,
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return "Email is required";
//                     } else if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
//                       return "Enter a valid email";
//                     }
//                     return null;
//                   },
//                 ),
//                 _spacer(isMobile ? 20 : 20),
//                 // Password Filed
//                 _buildTextField(
//                   controller: passwordController,
//                   hintText: AppConst.CreateAnAccount,
//                   icon: Icons.lock_outline_rounded,
//                   isMobile: isMobile,
//                   isPassword: isVisible,
//                   suffixIcon: _toggleIcon(isVisible, () {
//                     setState(() => isVisible = !isVisible);
//                   }, isMobile),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return "Password is required";
//                     } else if (value.length < 6) {
//                       return "Password must be at least 6 characters";
//                     }
//                     return null;
//                   },
//                 ),
//                 _spacer(isMobile ? 20 : 20),
//                 // Conform Password Filed
//                 _buildTextField(
//                   controller: rePasswordController,
//                   hintText: AppConst.RetypeYourPassword,
//                   icon: Icons.lock_outline_rounded,
//                   isMobile: isMobile,
//                   isPassword: isReVisible,
//                   suffixIcon: _toggleIcon(isReVisible, () {
//                     setState(() => isReVisible = !isReVisible);
//                   }, isMobile),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return "Confirm password is required";
//                     } else if (value.length < 6) {
//                       return "Password must be at least 6 characters";
//                     } else if (value != passwordController.text) {
//                       return "Password do not match";
//                     }
//                     return null;
//                   },
//                 ),
//                 _spacer(isMobile ? 10 : 20),
//                 // Signup Button
//                 Opacity(
//                   opacity: _isLoading ? 0.5 : 1,
//                   child: IgnorePointer(
//                     ignoring: _isLoading,
//                     child: CommonButton(
//                       color: AppColor.primaryColor,
//                       isLoader: _isLoading,
//                       text: AppConst.SignUp,
//                       onPressed: _onSignUp,
//                     ),
//                   ),
//                 ),
//                 _spacer(screenHeight * (isMobile ? 0.03 : 0.05)),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hintText,
//     required IconData icon,
//     required bool isMobile,
//     bool isPassword = false,
//     Widget? suffixIcon,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: isPassword,
//       style: TextStyle(fontSize: isMobile ? 16 : 18),
//       validator: validator,
//       decoration: InputDecoration(
//         contentPadding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
//         prefixIcon: Icon(icon, size: isMobile ? 20 : 24),
//         hintText: hintText,
//         hintStyle: TextStyle(
//           color: AppColor.grey4,
//           fontSize: isMobile ? 14 : 16,
//         ),
//         suffixIcon: suffixIcon,
//       ),
//     );
//   }

//   Widget _buildGreetingText() => Text(
//     "Hello there!",
//     style: TextStyle(
//       fontSize: 30,
//       color: AppColor.cyan,
//       fontWeight: FontWeight.bold,
//     ),
//   );

//   Widget _toggleIcon(bool isVisible, VoidCallback onTap, bool isMobile) {
//     return IconButton(
//       onPressed: onTap,
//       icon: Icon(
//         isVisible ? Icons.visibility_off : Icons.visibility,
//         size: isMobile ? 20 : 24,
//       ),
//     );
//   }

//   Widget _spacer(double height) => SizedBox(height: height);
// }
