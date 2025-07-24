class GetDisappearSettingResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  int? days;

  GetDisappearSettingResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.days,
  });

  GetDisappearSettingResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    days = json['data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    data['data'] = this.days;
    return data;
  }
}

class UpdateDisappearSettingResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  String? data;

  UpdateDisappearSettingResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.data,
  });

  UpdateDisappearSettingResponseModel.fromJson(Map<String, dynamic> json) {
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
