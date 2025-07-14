import 'dart:convert';
import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/admin/models/create_user_response_model.dart';
import 'package:chat_app/app/modules/admin/models/remove_user_response_model.dart';
import 'package:chat_app/app/modules/super_admin/models/get_admin_user_chat_tree_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SuperAdminProvider extends ChangeNotifier {
  List<AdminUserChatTreeData> _getAdminList = [];

  List<AdminUserChatTreeData> get getAdminList => _getAdminList;

  // List<GetUserList> _getAdminList = [];

  // List<GetUserList> get getAdminList => _getAdminList;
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

  Future<void> createAdmin({
    required BuildContext context,
    required String username,
    required String firstName,
    required String lastname,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.createAdmin,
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
        CreateUserResponseModel _createAdminResponse =
            CreateUserResponseModel.fromJson(decoded);

        if (_createAdminResponse.status == 200 &&
            _createAdminResponse.isSuccess == true) {
          if (_createAdminResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  _createAdminResponse.message ?? "Create Admin Successfully",
            );
            Navigator.pop(context);
            Provider.of<SuperAdminProvider>(
              context,
              listen: false,
            ).fetchAdmin(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: _createAdminResponse.message ?? "",
          );
        }

        notifyListeners();
        _setLoading(false);
      }
    } catch (e) {
      debugPrint("❌ Failed to Create User: $e");
      _setLoading(false);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchAdmin({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdmin,
        queryParameter: "superAdminId=${userId}",
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetAdminUserChatTreeModel getAdminResponse =
            GetAdminUserChatTreeModel.fromJson(decoded);
        final List<dynamic> data = decoded['data'] ?? [];

        if (getAdminResponse.status == 200 && getAdminResponse.isSuccess!) {
          if (getAdminResponse.adminUserChatTreeData != null) {
            // _getAdminList = data.map((e) => GetUserList.fromJson(e)).toList();
            _getAdminList = data
                .map((e) => AdminUserChatTreeData.fromJson(e))
                .toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getAdminResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing admin data: $e");
    } finally {
      _setLoading(false);
    }
  }

  /*Future<void> fetchAdmin({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdmin,
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetUserResponseModel getAdminResponse = GetUserResponseModel.fromJson(
          decoded,
        );
        final List<dynamic> data = decoded['data'] ?? [];

        if (getAdminResponse.status == 200 && getAdminResponse.isSuccess!) {
          if (getAdminResponse.getUserList != null) {
            _getAdminList = data.map((e) => GetUserList.fromJson(e)).toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getAdminResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing admin data: $e");
    } finally {
      _setLoading(false);
    }
  }*/

  Future<void> updateAdmin({
    required BuildContext context,
    required String id,
    required String firstName,
    required String lastname,
    required String password,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.updateAdmin,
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
        CreateUserResponseModel updateAdminResponse =
            CreateUserResponseModel.fromJson(decoded);

        if (updateAdminResponse.status == 200 &&
            updateAdminResponse.isSuccess == true) {
          if (updateAdminResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  updateAdminResponse.message ?? "Update Admin Successfully",
            );
            Navigator.pop(context);
            Provider.of<SuperAdminProvider>(
              context,
              listen: false,
            ).fetchAdmin(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: updateAdminResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Create User: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeAdmin({
    required BuildContext context,
    String? userId,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.deleteAdmin,
        urlParameter: userId,
        isDelete: true,
      );

      if (response != null) {
        DeleteUserResponseModel deleteAdminResponse =
            DeleteUserResponseModel.fromJson(json.decode(response.body));

        if (deleteAdminResponse.status == 200 &&
            deleteAdminResponse.isSuccess!) {
          if (deleteAdminResponse.data!) {
            showSnackBar(
              context: context,
              isSuccess: true,
              message: deleteAdminResponse.message ?? "",
            );

            Provider.of<SuperAdminProvider>(
              context,
              listen: false,
            ).fetchAdmin(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: deleteAdminResponse.message ?? "",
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
