class GetUserResponse {
  int? status;
  bool? isSuccess;
  String? message;
  UserData? userData;

  GetUserResponse({this.status, this.isSuccess, this.message, this.userData});

  GetUserResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];

    userData = json['data'] != null
        ? new UserData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.userData != null) {
      data['data'] = this.userData!.toJson();
    }
    return data;
  }
}

class UserData {
  String? id;
  String? userName;
  String? firstName;
  String? lastName;
  String? roleName;
  bool? isActive;
  bool? isDeleted;

  UserData({
    this.id,
    this.userName,
    this.firstName,
    this.lastName,
    this.roleName,
    this.isActive,
    this.isDeleted,
  });

  UserData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['userName'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    roleName = json['roleName'];
    isActive = json['isActive'];
    isDeleted = json['isDeleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userName'] = this.userName;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['roleName'] = this.roleName;
    data['isActive'] = this.isActive;
    data['isDeleted'] = this.isDeleted;
    return data;
  }
}
