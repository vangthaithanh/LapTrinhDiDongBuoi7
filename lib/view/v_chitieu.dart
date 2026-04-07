import 'package:flutter/material.dart';

import '../database/data_chitieu.dart';
import '../model/chi_tieu.dart';

class ChiTieuListScreen extends StatefulWidget {
  const ChiTieuListScreen({super.key});

  @override
  State<ChiTieuListScreen> createState() => _ChiTieuListScreenState();
}

class _ChiTieuListScreenState extends State<ChiTieuListScreen> {
  final DatabaseHelper db = DatabaseHelper();

  late Future<List<ChiTieu>> chiTieus;
  double tongTien = 0;

  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      chiTieus = db.getChiTieus();
    });
    _loadTongTien();
  }

  Future<void> _loadTongTien() async {
    final total = await db.getTongChiTieu();
    if (!mounted) return;
    setState(() {
      tongTien = total;
    });
  }

  double _parseDouble(String value) {
    return double.tryParse(value.replaceAll(',', '.')) ?? 0;
  }

  List<ChiTieu> _filterChiTieu(List<ChiTieu> list) {
    if (_searchKeyword.trim().isEmpty) return list;

    final keyword = _searchKeyword.toLowerCase().trim();

    return list.where((item) {
      return item.noiDung.toLowerCase().contains(keyword) ||
          item.ghiChu.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> _showChiTieuDialog({ChiTieu? chiTieu}) async {
    final noiDungController =
    TextEditingController(text: chiTieu?.noiDung ?? '');
    final soTienController = TextEditingController(
      text: chiTieu != null ? chiTieu.soTien.toStringAsFixed(0) : '',
    );
    final ghiChuController =
    TextEditingController(text: chiTieu?.ghiChu ?? '');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            chiTieu == null ? 'Thêm khoản chi' : 'Cập nhật khoản chi',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: noiDungController,
                    decoration: const InputDecoration(
                      labelText: 'Nội dung chi tiêu',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập nội dung chi tiêu';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: soTienController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Số tiền',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số tiền';
                      }

                      final soTien = _parseDouble(value);
                      if (soTien <= 0) {
                        return 'Số tiền phải lớn hơn 0';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: ghiChuController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập ghi chú';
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

                final item = ChiTieu(
                  id: chiTieu?.id,
                  noiDung: noiDungController.text.trim(),
                  soTien: _parseDouble(soTienController.text),
                  ghiChu: ghiChuController.text.trim(),
                );

                if (chiTieu == null) {
                  await db.insertChiTieu(item);
                } else {
                  await db.updateChiTieu(item);
                }

                if (!mounted) return;
                Navigator.pop(context);
                _loadData();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      chiTieu == null
                          ? 'Thêm khoản chi thành công'
                          : 'Cập nhật khoản chi thành công',
                    ),
                  ),
                );
              },
              child: Text(chiTieu == null ? 'Thêm' : 'Lưu'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteChiTieu(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text('Bạn có chắc muốn xóa khoản chi này không?'),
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
      await db.deleteChiTieu(id);
      _loadData();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Xóa khoản chi thành công')),
      );
    }
  }

  String _formatMoney(double value) {
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý chi tiêu cá nhân'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showChiTieuDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Tổng chi tiêu: ${_formatMoney(tongTien)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchKeyword = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm theo nội dung hoặc ghi chú...',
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
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<ChiTieu>>(
              future: chiTieus,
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
                    child: Text('Chưa có khoản chi nào'),
                  );
                }

                final data = _filterChiTieu(snapshot.data!);

                if (data.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy khoản chi phù hợp'),
                  );
                }

                return ListView.separated(
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = data[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.attach_money),
                        ),
                        title: Text(
                          item.noiDung,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Số tiền: ${_formatMoney(item.soTien)}'),
                            Text('Ghi chú: ${item.ghiChu}'),
                          ],
                        ),
                        trailing: Wrap(
                          spacing: 0,
                          children: [
                            IconButton(
                              icon:
                              const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () =>
                                  _showChiTieuDialog(chiTieu: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                if (item.id != null) {
                                  _deleteChiTieu(item.id!);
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