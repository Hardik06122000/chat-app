class GetChatHistoryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<ChatHistoryList>? chatHistoryList;

  GetChatHistoryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.chatHistoryList,
  });

  GetChatHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];

    if (json['data'] != null) {
      chatHistoryList = <ChatHistoryList>[];
      json['data'].forEach((v) {
        chatHistoryList!.add(new ChatHistoryList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;

    if (this.chatHistoryList != null) {
      data['data'] = this.chatHistoryList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ChatHistoryList {
  String? id;
  String? fromUserId;
  String? toUserId;
  String? message;
  String? sentAt;
  bool? isDeleted;

  ChatHistoryList({
    this.id,
    this.fromUserId,
    this.toUserId,
    this.message,
    this.sentAt,
    this.isDeleted,
  });

  ChatHistoryList.fromJson(Map<String, dynamic> json) {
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
