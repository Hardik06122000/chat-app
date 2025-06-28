class GetUserResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<GetUserList>? getUserList;

  GetUserResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.getUserList,
  });

  GetUserResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    if (json['data'] != null) {
      getUserList = <GetUserList>[];
      json['data'].forEach((v) {
        getUserList!.add(new GetUserList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.getUserList != null) {
      data['data'] = this.getUserList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetUserList {
  String? id;
  String? name;
  String? lastName;
  String? userName;

  GetUserList({this.id, this.name, this.lastName, this.userName});

  GetUserList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    lastName = json['lastName'];
    userName = json['userName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['lastName'] = this.lastName;
    data['userName'] = this.userName;
    return data;
  }
}
