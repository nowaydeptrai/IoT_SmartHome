class LinkedAccountModel {
  final String id;
  final String provider;
  final String? accountEmail;

  const LinkedAccountModel({
    required this.id,
    required this.provider,
    this.accountEmail,
  });
}
