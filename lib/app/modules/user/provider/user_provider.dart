import 'dart:convert';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/user/models/get_all_user_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  List<GetAllUserList> _getAllUserList = [];

  List<GetAllUserList> get getAllUserList => _getAllUserList;
  bool get isLoading => _isLoading;

  bool _isLoading = false;

  void setLoadingAfterBuild(bool value) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setLoading(value);
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> fetchUser({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getUser,
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetAllUserResponseModel getAllUserResponse =
            GetAllUserResponseModel.fromJson(decoded);

        final List<dynamic> data = decoded['data'] ?? [];

        if (getAllUserResponse.status == 200 && getAllUserResponse.isSuccess!) {
          if (getAllUserResponse.getAllUserList != null) {
            _getAllUserList = data
                .map((e) => GetAllUserList.fromJson(e))
                .toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getAllUserResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing user data: $e");
    } finally {
      _setLoading(false);
    }
  }
}
