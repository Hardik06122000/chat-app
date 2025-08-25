class SendGroupMessageResponse {
  int? status;
  bool? isSuccess;
  String? message;
  Data? data;

  SendGroupMessageResponse({
    this.status,
    this.isSuccess,
    this.message,
    this.data,
  });

  SendGroupMessageResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? id;
  String? fromUserId;
  String? groupId;
  String? message;
  String? sentAt;
  bool? isDeleted;
  bool? isActive;

  Data({
    this.id,
    this.fromUserId,
    this.groupId,
    this.message,
    this.sentAt,
    this.isDeleted,
    this.isActive,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['fromUserId'];
    groupId = json['groupId'];
    message = json['message'];
    sentAt = json['sentAt'];
    isDeleted = json['isDeleted'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fromUserId'] = this.fromUserId;
    data['groupId'] = this.groupId;
    data['message'] = this.message;
    data['sentAt'] = this.sentAt;
    data['isDeleted'] = this.isDeleted;
    data['isActive'] = this.isActive;
    return data;
  }
}
