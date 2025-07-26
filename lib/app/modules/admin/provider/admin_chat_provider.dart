import 'dart:convert';
import 'dart:developer';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/data/common_model.dart';
import 'package:chat_app/app/modules/admin/models/get_admin_chat_history_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class AdminChatHistoryProvider extends ChangeNotifier {
  List<Messages> _getAdminChatHistoryList = [];
  List<Messages> get getAdminChatHistoryList => _getAdminChatHistoryList;

  bool get isLoading => _isLoading;
  bool _isLoading = false;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  bool _isFetchingMore = false;
  bool get isFetchingMore => _isFetchingMore;

  void setLoadingAfterBuild(bool value) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setLoading(value);
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> fetchAdminChatHistory({
    required BuildContext context,
    required String fromUserId,
    required String toUserId,
    int pageNumber = 1,
    bool isLoadMore = false,
  }) async {
    if (isLoadMore) {
      _isFetchingMore = true;
      notifyListeners();
    } else {
      _setLoading(true);
    }

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getAdminChatHistory,
        queryParameter:
            "fromUserId=${fromUserId}&toUserId=${toUserId}&pageNumber=${pageNumber}&pageSize=50",
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetAdminChatHistoryResponseModel getChatHistoryResponse =
            GetAdminChatHistoryResponseModel.fromJson(decoded);

        if (getChatHistoryResponse.status == 200 &&
            getChatHistoryResponse.isSuccess!) {
          final newMessages =
              getChatHistoryResponse.adminChatHistoryData?.messages ?? [];

          if (isLoadMore) {
            _getAdminChatHistoryList.addAll(newMessages);
          } else {
            _getAdminChatHistoryList = newMessages.toList();
          }

          // Check if more data is available
          _hasMore = newMessages.length >= 20; // Adjust if page size differs
          _currentPage = pageNumber;
        } else {
          showSnackBar(
            context: context,
            message: getChatHistoryResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing user data: $e");
    } finally {
      if (isLoadMore) {
        _isFetchingMore = false;
      } else {
        _setLoading(false);
      }
    }
  }

  Future<void> editAdminUserChat({
    required BuildContext context,
    required String messageId,
    required String message,
  }) async {
    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.editAdminUserChat,
        urlParameter: messageId,
        queryParameter: "newText=${message}",
        isPut: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        CommonResponseModel editAdminUserChatResponse =
            CommonResponseModel.fromJson(decoded);

        if (editAdminUserChatResponse.status == 200 &&
            editAdminUserChatResponse.isSuccess!) {
          log("Edit Admin Message Chat ${editAdminUserChatResponse.message}");
        } else {
          showSnackBar(
            context: context,
            message: editAdminUserChatResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing edit admin user chat data: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteAdminUserChat({
    required BuildContext context,
    required String messageId,
  }) async {
    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.deleteAdminUserChat,
        urlParameter: messageId,
        isDelete: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        CommonResponseModel deleteAdminUserChatResponse =
            CommonResponseModel.fromJson(decoded);

        if (deleteAdminUserChatResponse.status == 200 &&
            deleteAdminUserChatResponse.isSuccess!) {
          showSnackBar(
            context: context,
            isSuccess: true,
            message: deleteAdminUserChatResponse.message ?? "",
          );
        } else {
          showSnackBar(
            context: context,
            message: deleteAdminUserChatResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing delete admin user chat data: $e");
    } finally {
      _setLoading(false);
    }
  }
}
