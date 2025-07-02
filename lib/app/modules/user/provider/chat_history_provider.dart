import 'dart:convert';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/utils/api_services.dart';
import 'package:chat_app/app/modules/user/models/get_chat_history_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class ChatHistoryProvider extends ChangeNotifier {
  List<ChatHistoryList> _getChatHistoryList = [];

  List<ChatHistoryList> get getChatHistoryList => _getChatHistoryList;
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

  Future<void> fetchChatHistory({
    required BuildContext context,
    required String toUserId,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getChatHistory,
        urlParameter: toUserId,
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetChatHistoryResponseModel getChatHistoryResponse =
            GetChatHistoryResponseModel.fromJson(decoded);

        if (getChatHistoryResponse.status == 200 &&
            getChatHistoryResponse.isSuccess!) {
          if (getChatHistoryResponse.chatHistoryList != null) {
            _getChatHistoryList = getChatHistoryResponse
                .chatHistoryList!
                .reversed
                .toList();
          }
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
      _setLoading(false);
    }
  }
}
