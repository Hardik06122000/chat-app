class GetAdminChatHistoryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  AdminChatHistoryData? adminChatHistoryData;

  GetAdminChatHistoryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.adminChatHistoryData,
  });

  GetAdminChatHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    adminChatHistoryData = json['data'] != null
        ? new AdminChatHistoryData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.adminChatHistoryData != null) {
      data['data'] = this.adminChatHistoryData!.toJson();
    }
    return data;
  }
}

class AdminChatHistoryData {
  int? totalCount;
  List<Messages>? messages;

  AdminChatHistoryData({this.totalCount, this.messages});

  AdminChatHistoryData.fromJson(Map<String, dynamic> json) {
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
  bool? isActive;

  Messages({
    this.id,
    this.fromUserId,
    this.toUserId,
    this.message,
    this.sentAt,
    this.isDeleted,
    this.isActive,
  });

  Messages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['fromUserId'];
    toUserId = json['toUserId'];
    message = json['message'];
    sentAt = json['sentAt'];
    isDeleted = json['isDeleted'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fromUserId'] = this.fromUserId;
    data['toUserId'] = this.toUserId;
    data['message'] = this.message;
    data['sentAt'] = this.sentAt;
    data['isDeleted'] = this.isDeleted;
    data['isActive'] = this.isActive;
    return data;
  }
}
