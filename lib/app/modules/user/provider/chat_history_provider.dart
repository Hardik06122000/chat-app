import 'dart:convert';
import 'dart:developer';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/user/models/get_disappear_setting_response_model.dart';
import 'package:chat_app/app/modules/user/models/get_user_chat_history_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class ChatHistoryProvider extends ChangeNotifier {
  List<Messages> _getChatHistoryList = [];
  List<Messages> get getChatHistoryList => _getChatHistoryList;

  bool get isLoading => _isLoading;
  bool _isLoading = false;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _days = 0;
  int get days => _days;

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

  void editLocalMessage(String messageId, String newMessage) {
    final index = _getChatHistoryList.indexWhere((msg) => msg.id == messageId);
    if (index != -1) {
      _getChatHistoryList[index].message = newMessage;
      notifyListeners();
    }
  }

  void deleteLocalMessage(String messageId) {
    _getChatHistoryList.removeWhere((msg) => msg.id == messageId);
    notifyListeners();
  }

  Future<void> fetchChatHistory({
    required BuildContext context,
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
        endpoint: ApiConst.getUserChatHistory,
        queryParameter:
            "toUserId=${toUserId}&pageNumber=${pageNumber}&pageSize=50",
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetUserChatHistoryResponseModel getChatHistoryResponse =
            GetUserChatHistoryResponseModel.fromJson(decoded);

        if (getChatHistoryResponse.status == 200 &&
            getChatHistoryResponse.isSuccess!) {
          // final newMessages =
          //     (getChatHistoryResponse.chatHistory?.messages ?? [])
          //         .where((m) => m.isDeleted == false)
          //         .toList();

          // if (isLoadMore) {
          //   _getChatHistoryList.addAll(
          //     newMessages.where((m) => m.isDeleted == false),
          //   );
          // } else {
          //   _getChatHistoryList = newMessages
          //       .where((m) => m.isDeleted == false)
          //       .toList();
          // }

          final newMessages =
              (getChatHistoryResponse.userChatHistory?.messages ?? []).toList();

          if (isLoadMore) {
            _getChatHistoryList.addAll(newMessages);
          } else {
            _getChatHistoryList = newMessages.toList();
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

  Future<void> fetchDisappearSetting({
    required BuildContext context,
    required String toUserId,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getDisappearSetting,
        queryParameter: "withUserId=$toUserId",
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetDisappearSettingResponseModel getDisappearSettingResponse =
            GetDisappearSettingResponseModel.fromJson(decoded);

        if (getDisappearSettingResponse.status == 200 &&
            getDisappearSettingResponse.isSuccess!) {
          if (getDisappearSettingResponse.days != null) {
            _days = getDisappearSettingResponse.days ?? 0;
          }
        } else {
          showSnackBar(
            context: context,
            message: getDisappearSettingResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing disappear setting data: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateDisappearSetting({
    required BuildContext context,
    required String toUserId,
    required int expiryDays,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.updateDisappearSetting,
        isPost: true,
        Object: {"withUserId": toUserId, "expiryType": expiryDays},
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        UpdateDisappearSettingResponseModel updateDisappearSettingResponse =
            UpdateDisappearSettingResponseModel.fromJson(decoded);

        if (updateDisappearSettingResponse.status == 200 &&
            updateDisappearSettingResponse.isSuccess!) {
          log(
            "Update disappear setting data ${updateDisappearSettingResponse.message}",
          );
        } else {
          showSnackBar(
            context: context,
            message: updateDisappearSettingResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing update disappear setting data: $e");
    } finally {
      _setLoading(false);
    }
  }
}
