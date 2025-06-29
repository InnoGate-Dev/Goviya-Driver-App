class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String employeeId;
  final String profileImage;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.employeeId,
    this.profileImage = '',
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? employeeId,
    String? profileImage,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      employeeId: employeeId ?? this.employeeId,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}