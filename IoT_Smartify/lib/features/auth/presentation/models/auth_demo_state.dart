class AuthDemoState {
  final String? selectedCountry;
  final String homeName;
  final List<String> selectedRooms;
  final bool locationEnabled;
  final String mockAddress;

  const AuthDemoState({
    this.selectedCountry,
    this.homeName = 'My Home',
    this.selectedRooms = const [],
    this.locationEnabled = false,
    this.mockAddress = '701 7th Ave, New York, 10036, USA',
  });

  AuthDemoState copyWith({
    String? selectedCountry,
    String? homeName,
    List<String>? selectedRooms,
    bool? locationEnabled,
    String? mockAddress,
  }) {
    return AuthDemoState(
      selectedCountry: selectedCountry ?? this.selectedCountry,
      homeName: homeName ?? this.homeName,
      selectedRooms: selectedRooms ?? this.selectedRooms,
      locationEnabled: locationEnabled ?? this.locationEnabled,
      mockAddress: mockAddress ?? this.mockAddress,
    );
  }
}

