class ProfileModel {
  final String id;
  final String? email;
  final String? name;

  const ProfileModel({
    required this.id,
    this.email,
    this.name,
  });
}
