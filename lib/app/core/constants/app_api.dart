class ApiConst {
  // AUTH
  static String signIn = "Auth/login";
  static String getAuth = "Auth/me";

  // SUPER ADMIN
  // static String getAdmin = "Admin/GetAllAdmin";
  static String getAdmin = "Admin/GetAdminUserChatTree";
  static String createAdmin = "Admin/RegisterAdmin";
  static String updateAdmin = "Admin";
  static String deleteAdmin = "Admin";

  // ADMIN
  // static String getAdminUser = "Admin/GetAllUser";
  static String getAdminUserChatSummary = "Admin/GetUserChatSummary";
  static String createUser = "User/RegisterUser";
  static String updateUser = "User";
  static String deleteUser = "User";

  // USER
  static String getUser = "User/GetAllUser";

  // Chat
  static String getAdminChatHistory = "Chat/history";
  static String getUserChatHistory = "Chat/user-history";
  static String getChatSummary = "Chat/summary";

  static String getDisappearSetting = "Chat/disappearSetting";
  static String updateDisappearSetting = "Chat/disaperarUpdate";

  static String deleteAdminUserChat = "Chat/delete";
  static String editAdminUserChat = "Chat/edit";

  static String chatUploadMedia = "Chat/UploadMedia";

  // Group
  static String createGroup = "GroupChat/create";
  static String getGroup = "GroupChat/list";
  static String getGroupMember = "GroupChat";
  static String updateGroup = "GroupChat/update";
  static String deleteGroup = "GroupChat/delete";

  static String addMembersToGroup = "GroupChat/AddMember";
  static String removeMembersToGroup = "GroupChat/RemoveMember";

  static String getGroupChatHistory = "GroupChat/GetGroupChatMessage";
  static String groupUploadMedia = "GroupChat/UploadGroupChatMedia";
  static String sendGroupMessage = "GroupChat/SendGroupMessage";
}
