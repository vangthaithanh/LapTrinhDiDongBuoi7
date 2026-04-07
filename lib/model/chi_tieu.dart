class ChiTieu {
  final int? id;
  final String noiDung;
  final double soTien;
  final String ghiChu;

  ChiTieu({
    this.id,
    required this.noiDung,
    required this.soTien,
    required this.ghiChu,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'noiDung': noiDung,
      'soTien': soTien,
      'ghiChu': ghiChu,
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory ChiTieu.fromMap(Map<String, dynamic> map) {
    return ChiTieu(
      id: map['id'] as int?,
      noiDung: map['noiDung'] as String? ?? '',
      soTien: (map['soTien'] as num?)?.toDouble() ?? 0,
      ghiChu: map['ghiChu'] as String? ?? '',
    );
  }

  ChiTieu copyWith({
    int? id,
    String? noiDung,
    double? soTien,
    String? ghiChu,
  }) {
    return ChiTieu(
      id: id ?? this.id,
      noiDung: noiDung ?? this.noiDung,
      soTien: soTien ?? this.soTien,
      ghiChu: ghiChu ?? this.ghiChu,
    );
  }
}