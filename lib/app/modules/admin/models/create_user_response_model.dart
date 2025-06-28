class CreateUserRequestModel {
  String? userName;
  String? firstName;
  String? lastName;
  String? password;

  CreateUserRequestModel({
    this.userName,
    this.firstName,
    this.lastName,
    this.password,
  });

  CreateUserRequestModel.fromJson(Map<String, dynamic> json) {
    userName = json['userName'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    password = json['password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userName'] = this.userName;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['password'] = this.password;
    return data;
  }
}

class CreateUserResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<String>? detailError;
  Data? data;

  CreateUserResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.detailError,
    this.data,
  });

  CreateUserResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    detailError = json['detailError'].cast<String>();
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    data['detailError'] = this.detailError;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? id;
  String? name;
  String? lastName;
  String? userName;

  Data({this.id, this.name, this.lastName, this.userName});

  Data.fromJson(Map<String, dynamic> json) {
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
