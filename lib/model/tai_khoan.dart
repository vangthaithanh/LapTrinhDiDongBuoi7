class TaiKhoan {
  final int? id;
  final String email;
  final String password;

  TaiKhoan({
    this.id,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'email': email,
      'password': password,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory TaiKhoan.fromMap(Map<String, dynamic> map) {
    return TaiKhoan(
      id: map['id'] as int?,
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
    );
  }
}