import 'dart:convert';

import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/modules/user/models/get_chat_summary_response_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';

class ChatProvider extends ChangeNotifier {
  List<ChatSummaryList> _getChatSummaryList = [];

  List<ChatSummaryList> get getChatSummaryList => _getChatSummaryList;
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

  Future<void> fetchChatSummary({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getChatSummary,
        isGet: true,
      );

      if (response != null) {
        final decoded = jsonDecode(response.body);
        GetChatSummaryResponseModel getChatSummaryResponse =
            GetChatSummaryResponseModel.fromJson(decoded);

        if (getChatSummaryResponse.status == 200 &&
            getChatSummaryResponse.isSuccess!) {
          if (getChatSummaryResponse.chatSummaryList != null) {
            _getChatSummaryList = getChatSummaryResponse.chatSummaryList ?? [];
          }
        } else {
          showSnackBar(
            context: context,
            message: getChatSummaryResponse.message ?? "",
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing chat summary data: $e");
    } finally {
      _setLoading(false);
    }
  }

  Stream<void> getChatSummaryStream({required BuildContext context}) async* {
    while (true) {
      await fetchChatSummary(context: context);
      yield null;
      await Future.delayed(Duration(seconds: 2));
    }
  }
}
