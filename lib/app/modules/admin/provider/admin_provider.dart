import 'dart:convert';
import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/admin/models/create_user_response_model.dart';
import 'package:chat_app/app/modules/admin/models/get_admin_user_chat_summary_response_model.dart';
import 'package:chat_app/app/modules/admin/models/remove_user_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminProvider extends ChangeNotifier {
  // List<GetUserList> _getUserList = [];
  // List<GetUserList> get getUserList => _getUserList;

  AdminUserChatSummaryResponse _adminUserChatSummaryResponse =
      AdminUserChatSummaryResponse();
  AdminUserChatSummaryResponse get adminUserChatSummaryResponse =>
      _adminUserChatSummaryResponse;

  List<Users> _getUserList = [];
  List<Users> get getUserList => _getUserList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isAddEditLoading = false;
  bool get isAddEditLoading => _isAddEditLoading;

  void setLoadingAfterBuild(bool value) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setLoading(value);
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setAddEditLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Create User API Call
  Future<void> createUser({
    required BuildContext context,
    required String username,
    required String firstName,
    required String lastname,
    required String password,
  }) async {
    _setAddEditLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.createUser,
        isPost: true,
        Object: CreateUserRequestModel(
          userName: username,
          firstName: firstName,
          lastName: lastname,
          password: password,
        ),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        CreateUserResponseModel _createUserResponse =
            CreateUserResponseModel.fromJson(decoded);

        if (_createUserResponse.status == 200 &&
            _createUserResponse.isSuccess == true) {
          if (_createUserResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  _createUserResponse.message ?? "Create User Successfully",
            );
            Navigator.pop(context);
            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).fetchUser(context: context, userID: userId!);
          }
        } else {
          showSnackBar(
            context: context,
            message: _createUserResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Create User: $e");
    } finally {
      _setAddEditLoading(false);
    }
  }

  // Fetch User API Call
  /* Future<void> fetchUser({
    required BuildContext context,
    required String userID,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdminUser,
        queryParameter: "adminId=$userID",
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetUserResponseModel getUserResponse = GetUserResponseModel.fromJson(
          decoded,
        );
        final List<dynamic> data = decoded['data'] ?? [];

        if (getUserResponse.status == 200 && getUserResponse.isSuccess!) {
          if (getUserResponse.getUserList != null) {
            _getUserList = data.map((e) => GetUserList.fromJson(e)).toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getUserResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing user data: $e");
    } finally {
      _setLoading(false);
    }
  }*/

  Future<void> fetchUser({
    required BuildContext context,
    required String userID,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdminUserChatSummary,
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetAdminUserChatSummaryResponseModel getAdminUserChatSummaryResponse =
            GetAdminUserChatSummaryResponseModel.fromJson(decoded);
        final List<dynamic> data = decoded['data']["users"] ?? [];

        if (getAdminUserChatSummaryResponse.status == 200 &&
            getAdminUserChatSummaryResponse.isSuccess!) {
          if (getAdminUserChatSummaryResponse.adminUserChatSummaryResponse !=
              null) {
            _adminUserChatSummaryResponse =
                getAdminUserChatSummaryResponse.adminUserChatSummaryResponse!;
            _getUserList = data.map((e) => Users.fromJson(e)).toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getAdminUserChatSummaryResponse.message ?? "",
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

  // Update User API Call
  Future<void> updateUser({
    required BuildContext context,
    required String id,
    required String firstName,
    required String lastname,
    required String password,
  }) async {
    _setAddEditLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.updateUser,
        urlParameter: id,
        isPut: true,
        Object: CreateUserRequestModel(
          firstName: firstName,
          lastName: lastname,
          password: password,
        ),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        CreateUserResponseModel updateUserResponse =
            CreateUserResponseModel.fromJson(decoded);

        if (updateUserResponse.status == 200 &&
            updateUserResponse.isSuccess == true) {
          if (updateUserResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message: updateUserResponse.message ?? "Update User Successfully",
            );
            Navigator.pop(context);
            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).fetchUser(context: context, userID: userId!);
          }
        } else {
          showSnackBar(
            context: context,
            message: updateUserResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Update User: $e");
    } finally {
      _setAddEditLoading(false);
    }
  }

  // Remove User API Call
  Future<void> removeUser({
    required BuildContext context,
    String? userID,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.deleteUser,
        urlParameter: userID,
        isDelete: true,
      );

      if (response != null) {
        DeleteUserResponseModel deleteUserResponse =
            DeleteUserResponseModel.fromJson(json.decode(response.body));

        if (deleteUserResponse.status == 200 && deleteUserResponse.isSuccess!) {
          if (deleteUserResponse.data!) {
            showSnackBar(
              context: context,
              isSuccess: true,
              message: deleteUserResponse.message ?? "",
            );
          }
        } else {
          showSnackBar(
            context: context,
            message: deleteUserResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
