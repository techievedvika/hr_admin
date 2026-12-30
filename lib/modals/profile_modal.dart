class ProfileModal {
  final int status;
  final String message;
  final ProfileData? data;

  ProfileModal({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProfileModal.fromJson(Map<String, dynamic> json) {
    return ProfileModal(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProfileData.fromJson(json['data']) : null,
    );
  }
}

class ProfileData {
  final int employeeId;
  final String firstName;
  final String? middleName;   // <-- FIXED
  final String? lastName;     // <-- FIXED
  final String emailId;
  final String mobileNo;
  final String dateOfBirth;
  final String location;
  final String username;
  final String roleName;
  final String profileImg;

  ProfileData({
    required this.employeeId,
    required this.firstName,
    this.middleName,
    this.lastName,
    required this.emailId,
    required this.mobileNo,
    required this.dateOfBirth,
    required this.location,
    required this.username,
    required this.roleName,
    required this.profileImg,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      employeeId: json['employee_id'] ?? 0,
      firstName: json['first_name'] ?? "",
      middleName: json['middle_name'] ?? "",
      lastName: json['last_name'] ?? "",
      emailId: json['email_id'] ?? "",
      mobileNo: json['mobile_no'] ?? "",
      dateOfBirth: json['date_of_birth'] ?? "",
      location: json['location'] ?? "",
      username: json['username'] ?? "",
      roleName: json['role_name'] ?? "",
      profileImg: json['profile_img'] ?? "",
    );
  }
}
