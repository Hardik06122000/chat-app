class GetGroupChatHistoryResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  GroupData? groupData;

  GetGroupChatHistoryResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.groupData,
  });

  GetGroupChatHistoryResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    groupData = json['data'] != null
        ? new GroupData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.groupData != null) {
      data['data'] = this.groupData!.toJson();
    }
    return data;
  }
}

class GroupData {
  int? totalCount;
  List<GroupMessages>? groupMessages;

  GroupData({this.totalCount, this.groupMessages});

  GroupData.fromJson(Map<String, dynamic> json) {
    totalCount = json['totalCount'];
    if (json['messages'] != null) {
      groupMessages = <GroupMessages>[];
      json['messages'].forEach((v) {
        groupMessages!.add(new GroupMessages.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['totalCount'] = this.totalCount;
    if (this.groupMessages != null) {
      data['messages'] = this.groupMessages!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GroupMessages {
  String? id;
  String? fromUserId;
  String? groupId;
  String? message;
  String? sentAt;
  String? mediaUrl;
  String? userName;

  GroupMessages({
    this.id,
    this.fromUserId,
    this.groupId,
    this.message,
    this.sentAt,
    this.mediaUrl,
    this.userName,
  });

  GroupMessages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['fromUserId'];
    groupId = json['groupId'];
    message = json['message'];
    sentAt = json['sentAt'];
    mediaUrl = json['mediaUrl'];
    userName = json['userName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fromUserId'] = this.fromUserId;
    data['groupId'] = this.groupId;
    data['message'] = this.message;
    data['sentAt'] = this.sentAt;
    data['mediaUrl'] = this.mediaUrl;
    data['userName'] = this.userName;
    return data;
  }
}
