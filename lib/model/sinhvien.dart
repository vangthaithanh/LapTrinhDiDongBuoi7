class SinhVien {
  final int? id;
  final String name;
  final String email;

  SinhVien({
    this.id,
    required this.name,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory SinhVien.fromMap(Map<String, dynamic> map) {
    return SinhVien(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
    );
  }

  SinhVien copyWith({
    int? id,
    String? name,
    String? email,
  }) {
    return SinhVien(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }
}