import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../database/db_helper.dart';
import '../model/sinhvien.dart';

class SinhVienListScreen00 extends StatefulWidget {
  const SinhVienListScreen00({super.key});

  @override
  State<SinhVienListScreen00> createState() => _SinhVienListScreen00State();
}

class _SinhVienListScreen00State extends State<SinhVienListScreen00> {
  final DatabaseHelper db = DatabaseHelper();
  late Future<List<SinhVien>> svs;

  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadSinhVien();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadSinhVien() {
    setState(() {
      svs = db.getSinhViens();
    });
  }

  Future<void> _showSinhVienDialog({SinhVien? sinhVien}) async {
    final nameController = TextEditingController(text: sinhVien?.name ?? '');
    final emailController = TextEditingController(text: sinhVien?.email ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            sinhVien == null ? 'Thêm sinh viên' : 'Cập nhật sinh viên',
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập họ tên';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vui lòng nhập email';
                    }
                    if (!value.contains('@')) {
                      return 'Email chưa hợp lệ';
                    }
                    return null;
                  },
                ),
              ],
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

                final sv = SinhVien(
                  id: sinhVien?.id,
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                );

                try {
                  if (sinhVien == null) {
                    await db.insertSinhVien(sv);
                  } else {
                    await db.updateSinhVien(sv);
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                  _loadSinhVien();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sinhVien == null
                            ? 'Thêm sinh viên thành công'
                            : 'Cập nhật sinh viên thành công',
                      ),
                    ),
                  );
                } on DatabaseException catch (e) {
                  String msg = 'Có lỗi xảy ra';

                  if (e.toString().contains('UNIQUE constraint failed')) {
                    msg = 'Email đã tồn tại';
                  }

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg)),
                  );
                }
              },
              child: Text(sinhVien == null ? 'Thêm' : 'Lưu'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteSinhVien(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc muốn xóa sinh viên này không?'),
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
      await db.deleteSinhVien(id);
      _loadSinhVien();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Xóa sinh viên thành công')),
      );
    }
  }

  List<SinhVien> _filterSinhVien(List<SinhVien> list) {
    if (_searchKeyword.trim().isEmpty) return list;

    final keyword = _searchKeyword.toLowerCase().trim();

    return list.where((sv) {
      final name = sv.name.toLowerCase();
      final email = sv.email.toLowerCase();

      return name.contains(keyword) || email.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách sinh viên'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSinhVienDialog(),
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
                hintText: 'Tìm theo tên hoặc email...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchKeyword.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchKeyword = '';
                    });
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SinhVien>>(
              future: svs,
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
                    child: Text('Chưa có thông tin sinh viên'),
                  );
                }

                final filteredData = _filterSinhVien(snapshot.data!);

                if (filteredData.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy sinh viên phù hợp'),
                  );
                }

                return ListView.separated(
                  itemCount: filteredData.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sv = filteredData[index];

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text('${sv.id ?? ''}'),
                      ),
                      title: Text(
                        sv.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        sv.email,
                        style: const TextStyle(color: Colors.blue),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _showSinhVienDialog(sinhVien: sv),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              if (sv.id != null) {
                                _deleteSinhVien(sv.id!);
                              }
                            },
                          ),
                        ],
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