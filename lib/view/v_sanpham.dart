import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'package:nguyenchithanh_baiitaptuoan7/database/data_sanpham.dart';
import '../model/san_pham.dart';

class SanPhamListScreen extends StatefulWidget {
  const SanPhamListScreen({super.key});

  @override
  State<SanPhamListScreen> createState() => _SanPhamListScreenState();
}

class _SanPhamListScreenState extends State<SanPhamListScreen> {
  final DatabaseHelper db = DatabaseHelper();
  late Future<List<SanPham>> sanPhams;

  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadSanPhams();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadSanPhams() {
    setState(() {
      sanPhams = db.getSanPhams();
    });
  }

  double _parseDouble(String value) {
    return double.tryParse(value.replaceAll(',', '.')) ?? 0;
  }

  Future<void> _showSanPhamDialog({SanPham? sanPham}) async {
    final maController = TextEditingController(text: sanPham?.ma ?? '');
    final tenController = TextEditingController(text: sanPham?.ten ?? '');
    final giaController = TextEditingController(
      text: sanPham != null ? sanPham.gia.toStringAsFixed(0) : '',
    );
    final giamGiaController = TextEditingController(
      text: sanPham != null ? sanPham.giamGia.toStringAsFixed(0) : '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(sanPham == null ? 'Thêm sản phẩm' : 'Cập nhật sản phẩm'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: maController,
                    decoration: const InputDecoration(
                      labelText: 'Mã sản phẩm',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập mã sản phẩm';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tenController,
                    decoration: const InputDecoration(
                      labelText: 'Tên sản phẩm',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập tên sản phẩm';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: giaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Đơn giá',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập đơn giá';
                      }

                      final gia = _parseDouble(value);
                      if (gia <= 0) {
                        return 'Đơn giá phải lớn hơn 0';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: giamGiaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Giảm giá',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập giảm giá';
                      }

                      final giamGia = _parseDouble(value);
                      final gia = _parseDouble(giaController.text);

                      if (giamGia < 0) {
                        return 'Giảm giá không được âm';
                      }

                      if (giamGia > gia) {
                        return 'Giảm giá không được lớn hơn giá';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final sp = SanPham(
                  id: sanPham?.id,
                  ma: maController.text.trim(),
                  ten: tenController.text.trim(),
                  gia: _parseDouble(giaController.text),
                  giamGia: _parseDouble(giamGiaController.text),
                );

                try {
                  if (sanPham == null) {
                    await db.insertSanPham(sp);
                  } else {
                    await db.updateSanPham(sp);
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                  _loadSanPhams();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sanPham == null
                            ? 'Thêm sản phẩm thành công'
                            : 'Cập nhật sản phẩm thành công',
                      ),
                    ),
                  );
                } on DatabaseException catch (e) {
                  String msg = 'Có lỗi xảy ra';

                  if (e.toString().contains('UNIQUE constraint failed')) {
                    msg = 'Mã sản phẩm đã tồn tại';
                  }

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg)),
                  );
                }
              },
              child: Text(sanPham == null ? 'Thêm' : 'Lưu'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteSanPham(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc muốn xóa sản phẩm này không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Không'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await db.deleteSanPham(id);
      _loadSanPhams();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Xóa sản phẩm thành công')),
      );
    }
  }

  void _showThongTinSanPham(SanPham sp) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Thông tin sản phẩm'),
          content: Text(sp.xuatThongTin()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  List<SanPham> _filterSanPhams(List<SanPham> list) {
    if (_searchKeyword.trim().isEmpty) return list;

    final keyword = _searchKeyword.toLowerCase().trim();

    return list.where((sp) {
      return sp.ma.toLowerCase().contains(keyword) ||
          sp.ten.toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sản phẩm'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSanPhamDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchKeyword = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm theo mã hoặc tên sản phẩm...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchKeyword.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchKeyword = '';
                    });
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SanPham>>(
              future: sanPhams,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Lỗi: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Chưa có sản phẩm nào'),
                  );
                }

                final data = _filterSanPhams(snapshot.data!);

                if (data.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy sản phẩm phù hợp'),
                  );
                }

                return ListView.separated(
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sp = data[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(sp.ma.isNotEmpty ? sp.ma[0] : '?'),
                        ),
                        title: Text(
                          sp.ten,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mã: ${sp.ma}'),
                            Text('Giá: ${sp.gia.toStringAsFixed(0)}'),
                            Text('Giảm giá: ${sp.giamGia.toStringAsFixed(0)}'),
                            Text(
                              'Thuế nhập khẩu: ${sp.tinhThueNhapKhau().toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        trailing: Wrap(
                          spacing: 0,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.info, color: Colors.blue),
                              onPressed: () => _showThongTinSanPham(sp),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _showSanPhamDialog(sanPham: sp),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                if (sp.id != null) {
                                  _deleteSanPham(sp.id!);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}