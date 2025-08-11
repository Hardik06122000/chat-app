import 'dart:convert';
import 'package:chat_app/app/core/constants/app_api.dart';
import 'package:chat_app/app/core/services/api_services.dart';
import 'package:chat_app/app/data/common_model.dart';
import 'package:chat_app/app/modules/user/models/group/add_members_to_group_response_model.dart';
import 'package:chat_app/app/modules/user/models/group/create_group_response_model.dart';
import 'package:chat_app/app/modules/user/models/group/get_group_member_response_model.dart';
import 'package:chat_app/app/modules/user/models/group/get_group_response_model.dart';
import 'package:chat_app/app/modules/user/models/group/update_group_reponse_model.dart';
import 'package:chat_app/app/widgets/common_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupProvider extends ChangeNotifier {
  List<GroupList> _getGroupList = [];
  List<GroupList> get getGroupList => _getGroupList;

  List<Members> _getGroupMemberList = [];
  List<Members> get getGroupMemberList => _getGroupMemberList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isAddEditLoading = false;
  bool get isAddEditLoading => _isAddEditLoading;

  void setLoadingAfterBuild(bool value) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setLoading(value);
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setAddEditLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Create Group API Call
  Future<void> createGroup({
    required BuildContext context,
    required String groupName,
    required String iconUrl,
    required List<String> memberIds,
  }) async {
    _setAddEditLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.createGroup,
        isPost: true,
        Object: CreateGroupRequestModel(
          name: groupName,
          iconUrl: iconUrl,
          memberIds: memberIds,
        ),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        CreateGroupResponseModel _createGroupResponse =
            CreateGroupResponseModel.fromJson(decoded);

        if (_createGroupResponse.status == 200 &&
            _createGroupResponse.isSuccess == true) {
          if (_createGroupResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  _createGroupResponse.message ?? "Create Group Successfully",
            );
            Navigator.pop(context);
            Provider.of<GroupProvider>(
              context,
              listen: false,
            ).fetchGroup(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: _createGroupResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Group User: $e");
    } finally {
      _setAddEditLoading(false);
    }
  }

  // Fetch Group API Call
  Future<void> fetchGroup({required BuildContext context}) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getGroup,
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetGroupResponseModel getGroupResponse = GetGroupResponseModel.fromJson(
          decoded,
        );
        final List<dynamic> data = decoded['data'] ?? [];

        if (getGroupResponse.status == 200 && getGroupResponse.isSuccess!) {
          if (getGroupResponse.groupList != null) {
            _getGroupList = data.map((e) => GroupList.fromJson(e)).toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getGroupResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing group data: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Fetch Group Member API Call
  Future<void> fetchGroupMember({
    required BuildContext context,
    required String groupId,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.getGroupMember,
        urlParameter: groupId,
        isGet: true,
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        GetGroupMemberResponseModel getGroupMemberResponse =
            GetGroupMemberResponseModel.fromJson(decoded);
        final List<dynamic> data = decoded['data']["members"] ?? [];

        if (getGroupMemberResponse.status == 200 &&
            getGroupMemberResponse.isSuccess!) {
          if (getGroupMemberResponse.groupMemberData != null &&
              getGroupMemberResponse.groupMemberData!.members!.isNotEmpty) {
            _getGroupMemberList = data.map((e) => Members.fromJson(e)).toList();
          }
        } else {
          showSnackBar(
            context: context,
            message: getGroupMemberResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Error parsing group member data: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Update Group API Call
  Future<void> updateGroup({
    required BuildContext context,
    required String groupId,
    required String groupName,
    required String groupImageUrl,
  }) async {
    _setAddEditLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.updateGroup,
        isPut: true,
        Object: UpdateGroupRequestModel(
          groupName: groupName,
          groupImageUrl: groupImageUrl,
          groupId: groupId,
        ),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        CommonResponseModel updateGroupResponse = CommonResponseModel.fromJson(
          decoded,
        );

        if (updateGroupResponse.status == 200 &&
            updateGroupResponse.isSuccess == true) {
          if (updateGroupResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  updateGroupResponse.message ?? "Update Group Successfully",
            );
            Navigator.pop(context);
            Provider.of<GroupProvider>(
              context,
              listen: false,
            ).fetchGroup(context: context);
          }
        } else {
          showSnackBar(
            context: context,
            message: updateGroupResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Update group: $e");
    } finally {
      _setAddEditLoading(false);
    }
  }

  // Remove Group API Call
  Future<void> removeGroup({
    required BuildContext context,
    String? groupID,
  }) async {
    _setLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.deleteGroup,
        urlParameter: groupID,
        isDelete: true,
      );

      if (response != null) {
        CommonResponseModel deleteGroupResponse = CommonResponseModel.fromJson(
          json.decode(response.body),
        );

        if (deleteGroupResponse.status == 200 &&
            deleteGroupResponse.isSuccess!) {
          showSnackBar(
            context: context,
            isSuccess: true,
            message: deleteGroupResponse.message ?? "",
          );
        } else {
          showSnackBar(
            context: context,
            message: deleteGroupResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Delete group: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Add Member To Group API Call
  Future<void> addMembersToGroup({
    required BuildContext context,
    required String groupId,
    required List<String> memberIds,
  }) async {
    _setAddEditLoading(true);

    try {
      final response = await apiCall(
        context: context,
        endpoint: ApiConst.addMembersToGroup,
        isPost: true,
        Object: AddMembersToGroupRequest(groupId: groupId, userIds: memberIds),
      );

      if (response != null) {
        final decoded = json.decode(response.body);
        CommonResponseModel _addMembersToGroupResponse =
            CommonResponseModel.fromJson(decoded);

        if (_addMembersToGroupResponse.status == 200 &&
            _addMembersToGroupResponse.isSuccess == true) {
          if (_addMembersToGroupResponse.data != null) {
            showSnackBar(
              isSuccess: true,
              context: context,
              message:
                  _addMembersToGroupResponse.data ??
                  "Create Member Successfully",
            );
            Navigator.pop(context);
            Provider.of<GroupProvider>(
              context,
              listen: false,
            ).fetchGroupMember(context: context, groupId: groupId);
          }
        } else {
          showSnackBar(
            context: context,
            message: _addMembersToGroupResponse.message ?? "",
          );
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Failed to Add Member To Group: $e");
    } finally {
      _setAddEditLoading(false);
    }
  }
}
