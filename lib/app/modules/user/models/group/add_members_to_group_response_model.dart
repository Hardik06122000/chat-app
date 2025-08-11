class AddMembersToGroupRequest {
  String? groupId;
  List<String>? userIds;

  AddMembersToGroupRequest({this.groupId, this.userIds});

  AddMembersToGroupRequest.fromJson(Map<String, dynamic> json) {
    groupId = json['groupId'];
    userIds = json['userIds'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['groupId'] = this.groupId;
    data['userIds'] = this.userIds;
    return data;
  }
}
