import 'package:chat_app/app/core/constants/app_color.dart';
import 'package:chat_app/app/core/constants/app_string.dart';
import 'package:chat_app/app/core/utils/utilsz.dart';
import 'package:chat_app/app/data/responsive_page.dart';
import 'package:chat_app/app/modules/auth/services/auth_services.dart';
import 'package:chat_app/app/modules/auth/views/signup_screen.dart';
import 'package:chat_app/app/modules/home/views/home_screen.dart';
import 'package:chat_app/app/widgets/common_button.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  final String rolename;
  const SignInScreen({super.key, required this.rolename});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = true;
  bool rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCredentials();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final remember = prefs.getBool('remember_me') ?? false;

    if (remember && savedEmail != null) {
      setState(() {
        emailController.text = savedEmail;
        rememberMe = remember;
      });
    }
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString('saved_email', emailController.text);
      await prefs.setBool('remember_me', true);
    } else {
      await prefs.remove('saved_email');
      await prefs.setBool('remember_me', false);
    }
  }

  void _onSignIn() async {
    if (_formKey.currentState!.validate()) {
      if (widget.rolename == "User") {
        await _saveCredentials();
      }

      // Simulated authentication (replace with actual backend call)
      final isValidUser =
          emailController.text == "test@example.com" &&
          passwordController.text == "123456";

      if (isValidUser) {
        if (widget.rolename == "Admin") {
          TokenStorage.saveRole("Admin");
        } else if (widget.rolename == "User") {
          TokenStorage.saveRole("User");
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        showSnackBar(context: context, message: "Invalid email or password");
      }
    }
  }

  // void _onSignIns() async {
  //   if (_formKey.currentState!.validate()) {
  //     if (mounted) setState(() => _isLoading = true);

  //     apiCall(
  //       endpoint: widget.rolename == "Member"
  //           ? ApiConst.memberSignIn
  //           : ApiConst.clientSignIn,
  //       context: context,
  //       isPost: true,
  //       isToken: false,
  //       Object: SignInRequestModel(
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

  //             widget.rolename == "Member"
  //                 ? Navigator.pushAndRemoveUntil(
  //                     context,
  //                     MaterialPageRoute(
  //                       builder: (_) => MemberDashboardScreen(),
  //                     ),
  //                     (route) => false,
  //                   )
  //                 : Navigator.pushAndRemoveUntil(
  //                     context,
  //                     MaterialPageRoute(
  //                       builder: (_) => ClientDashboardScreen(),
  //                     ),
  //                     (route) => false,
  //                   );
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
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        toolbarHeight: screenHeight * 0.15,
        title: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Login",
                style: TextStyle(color: AppColor.white, fontSize: 35),
              ),
              if (widget.rolename == "Admin")
                OutlinedButton(
                  onPressed: () {
                    _buildSignUpPrompt();
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(AppColor.white),
                  ),
                  child: Text("Register", style: TextStyle(fontSize: 18)),
                ),
            ],
          ),
        ),
      ),
      body: Container(
        color: AppColor.white,
        width: Utils.fullScreenWidth(context),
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
                SizedBox(height: isMobile ? 35 : 40),
                _buildGreetingText(),
                SizedBox(height: isMobile ? 20 : 30),
                Text(
                  AppConst.SignInDesc,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColor.grey5),
                ),
                SizedBox(height: isMobile ? 30 : 30),
                _buildTextField(
                  controller: emailController,
                  hintText: AppConst.EnterYourMail,
                  icon: Icons.email_outlined,
                  isMobile: isMobile,
                  isPassword: false,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Email is required";
                    } else if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                      return "Enter a valid email";
                    }
                    return null;
                  },
                ),
                SizedBox(height: isMobile ? 20 : 20),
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
                SizedBox(height: isMobile ? 10 : 20),
                if (widget.rolename == "User") _buildRememberMeRow(),
                SizedBox(height: isMobile ? 20 : 30),
                CommonButton(
                  color: AppColor.primaryColor,
                  isLoader: _isLoading,
                  text: AppConst.SignIn,
                  onPressed: _onSignIn,
                ),
                SizedBox(height: screenHeight * (isMobile ? 0.03 : 0.05)),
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

  Widget _buildSignUpPrompt() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text("Don't have an account? ", style: TextStyle(color: AppColor.grey4)),
      GestureDetector(
        onTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SignUpScreen()),
          );
        },
        child: Text(
          "Create an account",
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.cyan),
        ),
      ),
    ],
  );
}
