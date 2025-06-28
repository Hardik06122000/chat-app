import 'dart:convert';
import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/utils/api_services.dart';
import 'package:chat_app/app/modules/admin/models/create_user_response_model.dart';
import 'package:chat_app/app/modules/admin/models/get_user_response_model.dart';
import 'package:chat_app/app/modules/admin/models/remove_user_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminProvider extends ChangeNotifier {
  List<GetUserList> _getUserList = [];

  List<GetUserList> get getUserList => _getUserList;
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

  Future<void> createUser({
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
            ).fetchUser(context: context);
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
      _setLoading(false);
    }
  }

  Future<void> fetchUser({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdminUser,
        queryParameter: "adminId=$userId",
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
  }

  Future<void> updateUser({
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
        endpoint: ApiConst.createUser,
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
        CreateUserResponseModel _createUserResponse =
            CreateUserResponseModel.fromJson(decoded);

        if (_createUserResponse.status == 200 &&
            _createUserResponse.isSuccess == true) {
          if (_createUserResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  _createUserResponse.message ?? "Update User Successfully",
            );
            Navigator.pop(context);
            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).fetchUser(context: context);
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
      _setLoading(false);
    }
  }

  Future<void> removeUser({
    required BuildContext context,
    String? userId,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.deleteUser,
        urlParameter: "${userId}",
        isDelete: true,
      );

      if (response != null) {
        DeleteUserResponseModel deleteProductResponse =
            DeleteUserResponseModel.fromJson(json.decode(response.body));

        if (deleteProductResponse.status == 200 &&
            deleteProductResponse.isSuccess!) {
          if (deleteProductResponse.data!) {
            showSnackBar(
              context: context,
              isSuccess: true,
              message: deleteProductResponse.message ?? "",
            );

            Provider.of<AdminProvider>(
              context,
              listen: false,
            ).fetchUser(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: deleteProductResponse.message ?? "",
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
