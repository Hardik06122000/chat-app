class CreateGroupRequestModel {
  String? name;
  String? iconUrl;
  List<String>? memberIds;

  CreateGroupRequestModel({this.name, this.iconUrl, this.memberIds});

  CreateGroupRequestModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    iconUrl = json['iconUrl'];
    memberIds = json['memberIds'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['iconUrl'] = this.iconUrl;
    data['memberIds'] = this.memberIds;
    return data;
  }
}

class CreateGroupResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  Data? data;

  CreateGroupResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.data,
  });

  CreateGroupResponseModel.fromJson(Map<String, dynamic> json) {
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
  String? groupId;
  String? name;
  String? imageUrl;
  List<String>? memberIds;

  Data({this.groupId, this.name, this.imageUrl, this.memberIds});

  Data.fromJson(Map<String, dynamic> json) {
    groupId = json['groupId'];
    name = json['name'];
    imageUrl = json['imageUrl'];
    memberIds = json['memberIds'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['groupId'] = this.groupId;
    data['name'] = this.name;
    data['imageUrl'] = this.imageUrl;
    data['memberIds'] = this.memberIds;
    return data;
  }
}
