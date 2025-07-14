class GetChatHistoryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  ChatHistoryData? chatHistory;

  GetChatHistoryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.chatHistory,
  });

  GetChatHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    chatHistory = json['data'] != null
        ? new ChatHistoryData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.chatHistory != null) {
      data['data'] = this.chatHistory!.toJson();
    }
    return data;
  }
}

class ChatHistoryData {
  int? totalCount;
  List<Messages>? messages;

  ChatHistoryData({this.totalCount, this.messages});

  ChatHistoryData.fromJson(Map<String, dynamic> json) {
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
  bool? isDeleted;

  Messages({
    this.id,
    this.fromUserId,
    this.toUserId,
    this.message,
    this.sentAt,
    this.isDeleted,
  });

  Messages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['fromUserId'];
    toUserId = json['toUserId'];
    message = json['message'];
    sentAt = json['sentAt'];
    isDeleted = json['isDeleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fromUserId'] = this.fromUserId;
    data['toUserId'] = this.toUserId;
    data['message'] = this.message;
    data['sentAt'] = this.sentAt;
    data['isDeleted'] = this.isDeleted;
    return data;
  }
}
