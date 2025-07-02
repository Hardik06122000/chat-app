class GetChatSummaryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<ChatSummaryList>? chatSummaryList;

  GetChatSummaryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.chatSummaryList,
  });

  GetChatSummaryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    if (json['data'] != null) {
      chatSummaryList = <ChatSummaryList>[];
      json['data'].forEach((v) {
        chatSummaryList!.add(new ChatSummaryList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.chatSummaryList != null) {
      data['data'] = this.chatSummaryList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ChatSummaryList {
  String? userId;
  String? userName;
  bool? isOnline;
  late int unreadCount;
  String? lastMessage;
  String? lastMessageTime;

  ChatSummaryList({
    this.userId,
    this.userName,
    this.isOnline,
    this.unreadCount = 0,
    this.lastMessage,
    this.lastMessageTime,
  });

  ChatSummaryList.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    userName = json['userName'];
    isOnline = json['isOnline'];
    unreadCount = json['unreadCount'];
    lastMessage = json['lastMessage'];
    lastMessageTime = json['lastMessageTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['userName'] = this.userName;
    data['isOnline'] = this.isOnline;
    data['unreadCount'] = this.unreadCount;
    data['lastMessage'] = this.lastMessage;
    data['lastMessageTime'] = this.lastMessageTime;
    return data;
  }
}
