import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:chat_app/app/modules/auth/views/signin_screen.dart';
import 'package:chat_app/app/modules/home/views/home_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final rePasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool isVisible = true;
  bool isReVisible = true;
  bool _isAccepted = false;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    rePasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('saved_email');
    await prefs.setBool('remember_me', false);
  }

  void _onSignUp() async {
    if (_formKey.currentState!.validate()) {
      await _saveCredentials();

      final isValidUser =
          usernameController.text == "test" &&
          emailController.text == "test@example.com" &&
          passwordController.text == "123456";

      if (isValidUser) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        showSnackBar(context: context, message: "Invalid email or password");
      }
    }
  }

  // void _onSignUps() async {
  //   if (_formKey.currentState!.validate()) {
  //     if (mounted) setState(() => _isLoading = true);

  //     apiCall(
  //       endpoint: ApiConst.clientSignUp,
  //       context: context,
  //       isPost: true,
  //       isToken: false,
  //       Object: SignUpRequestModel(
  //         username: usernameController.text.trim(),
  //         email: emailController.text.trim(),
  //         password: passwordController.text.trim(),
  //       ),
  //     ).then((response) {
  //       if (response != null) {
  //         if (mounted)
  //           setState(() {
  //             SignInResponseModel signInResponse = SignInResponseModel.fromJson(
  //               jsonDecode(response.body),
  //             );
  //             _isLoading = false;
  //             _saveCredentials();
  //             userToken = signInResponse.accessToken;
  //             roleId = signInResponse.roleId.toString();
  //             log(userToken!);
  //             log(roleId!);

  //             TokenStorage.saveToken(userToken!);
  //             TokenStorage.saveRole(roleId!);

  //             Navigator.pushAndRemoveUntil(
  //               context,
  //               MaterialPageRoute(builder: (_) => ClientDashboardScreen()),
  //               (route) => false,
  //             );
  //           });
  //       } else {
  //         showSnackBar(context: context, message: "Something want wrong");
  //         if (mounted) setState(() => _isLoading = false);
  //       }
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final screenHeight = Utils.fullScreenHeight(context);

    return Scaffold(
      body: Container(
        color: AppColor.white,
        width: Utils.fullScreenWidth(context),
        height: screenHeight,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 20 : 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _spacer(isMobile ? 35 : 40),
                const Text(
                  "Hello",
                  style: TextStyle(
                    fontSize: 30,
                    color: AppColor.cyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "there!",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                _spacer(isMobile ? 20 : 30),
                Text(
                  AppConst.SignUpDesc,
                  style: TextStyle(color: AppColor.grey5),
                ),
                _spacer(isMobile ? 30 : 30),

                // Text Fields
                _buildTextField(
                  controller: usernameController,
                  hintText: AppConst.EnterYourName,
                  icon: Icons.person,
                  isMobile: isMobile,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Username is required";
                    }
                    return null;
                  },
                ),
                _spacer(isMobile ? 20 : 30),
                _buildTextField(
                  controller: emailController,
                  hintText: AppConst.EnterYourMail,
                  icon: Icons.email_outlined,
                  isMobile: isMobile,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Email is required";
                    } else if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                      return "Enter a valid email";
                    }
                    return null;
                  },
                ),
                _spacer(isMobile ? 20 : 20),
                _buildTextField(
                  controller: passwordController,
                  hintText: AppConst.CreateAnAccount,
                  icon: Icons.lock_outline_rounded,
                  isMobile: isMobile,
                  isPassword: isVisible,
                  suffixIcon: _toggleIcon(isVisible, () {
                    setState(() => isVisible = !isVisible);
                  }, isMobile),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Password is required";
                    } else if (value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                _spacer(isMobile ? 20 : 20),
                _buildTextField(
                  controller: rePasswordController,
                  hintText: AppConst.RetypeYourPassword,
                  icon: Icons.lock_outline_rounded,
                  isMobile: isMobile,
                  isPassword: isReVisible,
                  suffixIcon: _toggleIcon(isReVisible, () {
                    setState(() => isReVisible = !isReVisible);
                  }, isMobile),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Confirm password is required";
                    } else if (value.length < 6) {
                      return "Password must be at least 6 characters";
                    } else if (value != passwordController.text) {
                      return "Password do not match";
                    }
                    return null;
                  },
                ),
                _spacer(isMobile ? 10 : 20),

                // Terms & Conditions
                Row(
                  children: [
                    Checkbox(
                      activeColor: AppColor.primaryColor,
                      value: _isAccepted,
                      onChanged: (value) =>
                          setState(() => _isAccepted = value!),
                    ),
                    Expanded(child: _termsText()),
                  ],
                ),
                _spacer(isMobile ? 20 : 30),

                // Signup Button
                Opacity(
                  opacity: _isAccepted ? 1 : 0.5,
                  child: IgnorePointer(
                    ignoring: !_isAccepted,
                    child: CommonButton(
                      color: AppColor.primaryColor,
                      isLoader: _isLoading,
                      text: AppConst.SignUp,
                      onPressed: _onSignUp,
                    ),
                  ),
                ),
                _spacer(isMobile ? 20 : 30),

                // Footer
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: TextStyle(color: AppColor.grey4),
                      ),
                      const SizedBox(width: 5),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const SignInScreen(rolename: "Admin"),
                            ),
                          );
                        },
                        child: const Text(
                          "Sign in",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.cyan,
                          ),
                        ),
                      ),
                    ],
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
    bool isPassword = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(fontSize: isMobile ? 16 : 18),
      validator: validator,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        prefixIcon: Icon(icon, size: isMobile ? 20 : 24),
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppColor.grey4,
          fontSize: isMobile ? 14 : 16,
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _toggleIcon(bool isVisible, VoidCallback onTap, bool isMobile) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        isVisible ? Icons.visibility_off : Icons.visibility,
        size: isMobile ? 20 : 24,
      ),
    );
  }

  Widget _termsText() {
    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black),
        children: [
          const TextSpan(text: 'By signing up, you agree to our '),
          TextSpan(
            text: AppConst.TermsofService,
            style: const TextStyle(color: AppColor.cyan),
            recognizer: TapGestureRecognizer()
              ..onTap = () => print("Terms of Service tapped"),
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: AppConst.PrivacyPolicy,
            style: const TextStyle(color: AppColor.cyan),
            recognizer: TapGestureRecognizer()
              ..onTap = () => print("Privacy Policy tapped"),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }

  Widget _spacer(double height) => SizedBox(height: height);
}
