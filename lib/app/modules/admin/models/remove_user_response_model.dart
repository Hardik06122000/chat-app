class DeleteUserResponseModel {
  int? status;
  bool? isSuccess;
  String? message;
  bool? data;

  DeleteUserResponseModel({
    this.status,
    this.isSuccess,
    this.message,
    this.data,
  });

  DeleteUserResponseModel.fromJson(Map<String, dynamic> json) {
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
