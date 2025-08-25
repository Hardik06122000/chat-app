class GetUserChatHistoryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  UserChatHistoryData? userChatHistory;

  GetUserChatHistoryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.userChatHistory,
  });

  GetUserChatHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    userChatHistory = json['data'] != null
        ? new UserChatHistoryData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.userChatHistory != null) {
      data['data'] = this.userChatHistory!.toJson();
    }
    return data;
  }
}

class UserChatHistoryData {
  int? totalCount;
  List<Messages>? messages;

  UserChatHistoryData({this.totalCount, this.messages});

  UserChatHistoryData.fromJson(Map<String, dynamic> json) {
    totalCount = json['totalCount'];
    if (json['messages'] != null) {
      messages = <Messages>[];
      json['messages'].forEach((v) {
        messages!.add(new Messages.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalCount'] = this.totalCount;
    if (this.messages != null) {
      data['messages'] = this.messages!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Messages {
  String? id;
  String? fromUserId;
  String? toUserId;
  String? message;
  String? sentAt;
  String? mediaUrl;

  Messages({
    this.id,
    this.fromUserId,
    this.toUserId,
    this.message,
    this.sentAt,
    this.mediaUrl,
  });

  Messages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['fromUserId'];
    toUserId = json['toUserId'];
    message = json['message'];
    sentAt = json['sentAt'];
    mediaUrl = json['mediaUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fromUserId'] = this.fromUserId;
    data['toUserId'] = this.toUserId;
    data['message'] = this.message;
    data['sentAt'] = this.sentAt;
    data['mediaUrl'] = this.mediaUrl;
    return data;
  }
}
