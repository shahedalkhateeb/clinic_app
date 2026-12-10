class UserModel {
  final int? id;
  final String fullName;
  final String email;
  final String? phone;
  final String password;

  UserModel({
    this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.password,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      password: map['password'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'password': password,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  UserModel copyWith({String? fullName, String? email, String? phone}) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password,
    );
  }
}
