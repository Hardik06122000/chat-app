class GetGroupResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<GroupList>? groupList;

  GetGroupResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.groupList,
  });

  GetGroupResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    if (json['data'] != null) {
      groupList = <GroupList>[];
      json['data'].forEach((v) {
        groupList!.add(new GroupList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.groupList != null) {
      data['data'] = this.groupList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GroupList {
  String? groupId;
  String? name;
  String? imageUrl;
  String? createdOn;
  String? lastMessage;

  GroupList({
    this.groupId,
    this.name,
    this.imageUrl,
    this.createdOn,
    this.lastMessage,
  });

  GroupList.fromJson(Map<String, dynamic> json) {
    groupId = json['groupId'];
    name = json['name'];
    imageUrl = json['imageUrl'];
    createdOn = json['createdOn'];
    lastMessage = json['lastMessage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['groupId'] = this.groupId;
    data['name'] = this.name;
    data['imageUrl'] = this.imageUrl;
    data['createdOn'] = this.createdOn;
    data['lastMessage'] = this.lastMessage;
    return data;
  }
}
