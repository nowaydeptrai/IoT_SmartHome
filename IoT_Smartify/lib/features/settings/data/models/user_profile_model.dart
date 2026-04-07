class UserProfileModel {
  final int id;
  final String fullName;
  final String email;
  final String? avatarUrl;

  UserProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatarUrl,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'],
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'],
    );
  }
}
