class UpdateGroupRequestModel {
  String? groupId;
  String? groupName;
  String? groupImageUrl;

  UpdateGroupRequestModel({this.groupId, this.groupName, this.groupImageUrl});

  UpdateGroupRequestModel.fromJson(Map<String, dynamic> json) {
    groupId = json['groupId'];
    groupName = json['groupName'];
    groupImageUrl = json['groupImageUrl'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['groupId'] = this.groupId;
    data['groupName'] = this.groupName;
    data['groupImageUrl'] = this.groupImageUrl;
    return data;
  }
}
