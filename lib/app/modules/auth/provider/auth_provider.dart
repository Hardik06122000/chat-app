import 'dart:convert';
import 'dart:developer';
import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/utils/api_services.dart';
import 'package:chat_app/app/modules/auth/models/get_user_response_model.dart';
import 'package:chat_app/app/modules/auth/models/signin_response_model.dart';
import 'package:chat_app/app/core/preferences/shared_data.dart';
import 'package:chat_app/app/modules/admin/views/admin_home_screen.dart';
import 'package:chat_app/app/modules/super_admin/views/super_admin_home_screen.dart';
import 'package:chat_app/app/modules/user/services/signalR_services.dart';
import 'package:chat_app/app/modules/user/views/chat_screen.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  SignInResponseModel? _signinResponse;
  GetUserResponse? _getUserResponse;

  TextEditingController userNameController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();

  ChatHubService chatHubService = ChatHubService();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.signIn,
        isToken: false,
        isPost: true,
        Object: SignInRequestModel(userName: email, password: password),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        _signinResponse = SignInResponseModel.fromJson(decoded);

        if (_signinResponse?.token?.status == 200 &&
            _signinResponse?.token?.isSuccess == true) {
          if (_signinResponse!.token!.data!.isNotEmpty) {
            TokenStorage.saveToken(_signinResponse!.token!.data!);
            userToken = await TokenStorage.getToken();

            getAuth(context: context, token: _signinResponse!.token!.data!);
            chatHubService.connect();
            startConnection();
          }

          showSnackBar(
            isSuccess: true,
            context: context,
            message: "Login successfully",
          );
        } else {
          showSnackBar(
            context: context,
            message: _signinResponse?.token?.message ?? "",
          );
        }
        _setLoading(false);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Login: $e");
      _setLoading(false);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getAuth({
    required BuildContext context,
    required String token,
  }) async {
    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAuth,
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        _getUserResponse = GetUserResponse.fromJson(decoded);

        if (_getUserResponse?.status == 200 &&
            _getUserResponse?.isSuccess == true) {
          TokenStorage.saveRole(_getUserResponse!.userData!.roleName!);
          TokenStorage.saveId(_getUserResponse!.userData!.id!);
          role = await TokenStorage.getRole();
          userId = await TokenStorage.getId();

          userNameController.text = _getUserResponse!.userData!.userName ?? "";
          firstNameController.text =
              _getUserResponse!.userData!.firstName ?? "";
          lastNameController.text = _getUserResponse!.userData!.lastName ?? "";

          if (role == "SuperAdmin") {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => SuperAdminHomeScreen()),
              (route) => false,
            );
          } else if (role == "Admin") {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => AgentHomeScreen()),
              (route) => false,
            );
          } else if (role == "User") {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => ChatScreen()),
              (route) => false,
            );
          }
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Get Auth: $e");
    }
  }

  Future<void> startConnection() async {
    await chatHubService.hubConnection.start();
    log("✅ SignalR Connect");
  }
}
