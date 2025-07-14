class GetAdminUserChatTreeModel {
  int? status;
  bool? isSuccess;
  String? message;
  List<AdminUserChatTreeData>? adminUserChatTreeData;

  GetAdminUserChatTreeModel({
    this.status,
    this.isSuccess,
    this.message,
    this.adminUserChatTreeData,
  });

  GetAdminUserChatTreeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    isSuccess = json['isSuccess'];
    message = json['message'];
    if (json['data'] != null) {
      adminUserChatTreeData = <AdminUserChatTreeData>[];
      json['data'].forEach((v) {
        adminUserChatTreeData!.add(new AdminUserChatTreeData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['isSuccess'] = this.isSuccess;
    data['message'] = this.message;
    if (this.adminUserChatTreeData != null) {
      data['data'] = this.adminUserChatTreeData!
          .map((v) => v.toJson())
          .toList();
    }
    return data;
  }
}

class AdminUserChatTreeData {
  String? adminId;
  String? adminUserName;
  String? adminName;
  List<Users>? users;

  AdminUserChatTreeData({
    this.adminId,
    this.adminUserName,
    this.adminName,
    this.users,
  });

  AdminUserChatTreeData.fromJson(Map<String, dynamic> json) {
    adminId = json['adminId'];
    adminUserName = json['adminUserName'];
    adminName = json['adminName'];
    if (json['users'] != null) {
      users = <Users>[];
      json['users'].forEach((v) {
        users!.add(new Users.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['adminId'] = this.adminId;
    data['adminUserName'] = this.adminUserName;
    data['adminName'] = this.adminName;
    if (this.users != null) {
      data['users'] = this.users!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Users {
  String? userId;
  String? userFullName;
  String? userName;
  List<ChattedWith>? chattedWith;

  Users({this.userId, this.userFullName, this.userName, this.chattedWith});

  Users.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    userFullName = json['userFullName'];
    userName = json['userName'];
    if (json['chattedWith'] != null) {
      chattedWith = <ChattedWith>[];
      json['chattedWith'].forEach((v) {
        chattedWith!.add(new ChattedWith.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['userFullName'] = this.userFullName;
    data['userName'] = this.userName;
    if (this.chattedWith != null) {
      data['chattedWith'] = this.chattedWith!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ChattedWith {
  String? userId;
  String? userFullName;
  String? userName;

  ChattedWith({this.userId, this.userFullName, this.userName});

  ChattedWith.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    userFullName = json['userFullName'];
    userName = json['userName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['userFullName'] = this.userFullName;
    data['userName'] = this.userName;
    return data;
  }
}
