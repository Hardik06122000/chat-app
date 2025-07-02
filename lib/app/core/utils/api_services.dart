import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:chat_app/app/core/constants/app_variable.dart';
import 'package:chat_app/app/core/preferences/shared_data.dart';
import 'package:chat_app/app/modules/auth/views/signin_screen.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Live(Prod)
// String URL = "https://taskapi.avinyasoftware.com/api/";

// Staging(Dev)
// String URL = "https://embroideryapp.avinyasoftware.com/api/";

// Local
String URL =
    "https://e349-2401-4900-78ee-5d17-d00c-1580-3015-a011.ngrok-free.app/api/";

Future<http.Response?> apiCall({
  required String? endpoint,
  dynamic Object,
  String? queryParameter = "",
  String? urlParameter = "",
  bool isGet = false,
  bool isPost = false,
  bool isPut = false,
  bool isDelete = false,
  bool isToken = true,
  required BuildContext? context,
}) async {
  http.Response? response;

  final Map<String, String> _headers = {
    "Content-Type": "application/json",
    if (isToken) "Authorization": "Bearer ${userToken}",
  };

  if (urlParameter != "") {
    urlParameter = "/" + urlParameter!;
  }

  if (queryParameter != "") {
    queryParameter = "?" + queryParameter!;
  }

  final _requestBody = jsonEncode(Object);

  String URI = "$URL$endpoint$urlParameter$queryParameter";

  final uri = Uri.parse('$URI');

  try {
    if (isGet) {
      response = await http.get(headers: _headers, uri);
    }

    if (isPost) {
      response = await http.post(headers: _headers, uri, body: _requestBody);
    }

    if (isPut) {
      response = await http.put(headers: _headers, uri, body: _requestBody);
    }

    if (isDelete) {
      response = await http.delete(headers: _headers, uri);
    }

    logRequest(URI, _requestBody);

    if (response!.statusCode == HttpStatus.ok) {
      response = response;
    } else if (response.statusCode == HttpStatus.unauthorized) {
      _handleUnauthorized(context!, response.body);
      return null;
    } else {
      showSnackBar(
        context: context!,
        message: response.reasonPhrase ?? "Something want wrong",
      );
      return null;
    }
  } catch (e) {
    showSnackBar(context: context!, message: "❌ Error: ${e.toString()}");
    return null;
  }

  return response;
}

void _handleUnauthorized(BuildContext context, String message) {
  TokenStorage.deleteToken();
  showSnackBar(context: context, message: message);
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const SignInScreen()),
    (route) => false,
  );
}

void logRequest(String url, String body) {
  log("📤 Request URL: $url");
  log("📤 Request Body: $body");
}
