class GetGroupMemberResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  GroupMemberData? groupMemberData;

  GetGroupMemberResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.groupMemberData,
  });

  GetGroupMemberResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    groupMemberData = json['data'] != null
        ? new GroupMemberData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.groupMemberData != null) {
      data['data'] = this.groupMemberData!.toJson();
    }
    return data;
  }
}

class GroupMemberData {
  String? groupId;
  String? name;
  String? imageUrl;
  String? createdOn;
  List<Members>? members;

  GroupMemberData({
    this.groupId,
    this.name,
    this.imageUrl,
    this.createdOn,
    this.members,
  });

  GroupMemberData.fromJson(Map<String, dynamic> json) {
    groupId = json['groupId'];
    name = json['name'];
    imageUrl = json['imageUrl'];
    createdOn = json['createdOn'];
    if (json['members'] != null) {
      members = <Members>[];
      json['members'].forEach((v) {
        members!.add(new Members.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['groupId'] = this.groupId;
    data['name'] = this.name;
    data['imageUrl'] = this.imageUrl;
    data['createdOn'] = this.createdOn;
    if (this.members != null) {
      data['members'] = this.members!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Members {
  String? userId;
  String? role;
  String? joinedOn;
  String? memberName;

  Members({this.userId, this.role, this.joinedOn, this.memberName});

  Members.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    role = json['role'];
    joinedOn = json['joinedOn'];
    memberName = json['memberName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['role'] = this.role;
    data['joinedOn'] = this.joinedOn;
    data['memberName'] = this.memberName;
    return data;
  }
}
