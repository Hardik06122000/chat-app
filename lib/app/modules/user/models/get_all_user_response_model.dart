class GetAllUserResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<GetAllUserList>? getAllUserList;

  GetAllUserResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.getAllUserList,
  });

  GetAllUserResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    if (json['data'] != null) {
      getAllUserList = <GetAllUserList>[];
      json['data'].forEach((v) {
        getAllUserList!.add(new GetAllUserList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.getAllUserList != null) {
      data['data'] = this.getAllUserList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetAllUserList {
  String? id;
  String? name;
  String? lastName;
  String? userName;

  GetAllUserList({this.id, this.name, this.lastName, this.userName});

  GetAllUserList.fromJson(Map<String, dynamic> json) {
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
