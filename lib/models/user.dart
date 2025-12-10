class UpdateProfileResponse {
  final bool success;
  final int statusCode;
  final String message;
  final UserModel? data;

  UpdateProfileResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponse(
      success: json['success'] == true,
      statusCode: json['statusCode'] is int 
          ? json['statusCode'] 
          : int.tryParse(json['statusCode']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? UserModel.fromJson(json['data']) : null,
    );
  }
}

class UserModel {
  final String uid;
  final String email;
  final String username;
  final String? photoURL;
  final String? firstName;
  final String? lastName;
  final String role;
  final bool emailVerified;
  final String createdAt;
  final String updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    this.photoURL,
    this.firstName,
    this.lastName,
    required this.role,
    this.emailVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoURL: json['photoURL']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      role: json['role']?.toString() ?? 'user',
      emailVerified: json['emailVerified'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  // Convert to Map for storage
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'photoURL': photoURL,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'emailVerified': emailVerified,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
