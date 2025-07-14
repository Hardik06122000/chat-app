class SignInRequestModel {
  String? userName;
  String? password;
  String? deviceToken;
  int? deviceType;

  SignInRequestModel({
    this.userName,
    this.password,
    this.deviceToken,
    this.deviceType,
  });

  SignInRequestModel.fromJson(Map<String, dynamic> json) {
    userName = json['userName'];
    password = json['password'];
    deviceToken = json['deviceToken'];
    deviceType = json['deviceType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userName'] = this.userName;
    data['password'] = this.password;
    data['deviceToken'] = this.deviceToken;
    data['deviceType'] = this.deviceType;
    return data;
  }
}

class SignInResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  String? data;

  SignInResponseModel({this.status, this.isSuccess, this.message, this.data});

  SignInResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    data = json['data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    data['data'] = this.data;
    return data;
  }
}
