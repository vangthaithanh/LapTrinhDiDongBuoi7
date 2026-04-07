class SanPham {
  final int? id;
  final String ma;
  final String ten;
  final double gia;
  final double giamGia;

  SanPham({
    this.id,
    required this.ma,
    required this.ten,
    required this.gia,
    required this.giamGia,
  });

  double tinhThueNhapKhau() {
    return gia * 0.1;
  }

  String xuatThongTin() {
    return '''
Mã sản phẩm: $ma
Tên sản phẩm: $ten
Đơn giá: ${gia.toStringAsFixed(0)}
Giảm giá: ${giamGia.toStringAsFixed(0)}
Thuế nhập khẩu: ${tinhThueNhapKhau().toStringAsFixed(0)}
''';
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'ma': ma,
      'ten': ten,
      'gia': gia,
      'giamGia': giamGia,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory SanPham.fromMap(Map<String, dynamic> map) {
    return SanPham(
      id: map['id'] as int?,
      ma: map['ma'] as String? ?? '',
      ten: map['ten'] as String? ?? '',
      gia: (map['gia'] as num?)?.toDouble() ?? 0,
      giamGia: (map['giamGia'] as num?)?.toDouble() ?? 0,
    );
  }

  SanPham copyWith({
    int? id,
    String? ma,
    String? ten,
    double? gia,
    double? giamGia,
  }) {
    return SanPham(
      id: id ?? this.id,
      ma: ma ?? this.ma,
      ten: ten ?? this.ten,
      gia: gia ?? this.gia,
      giamGia: giamGia ?? this.giamGia,
    );
  }
}