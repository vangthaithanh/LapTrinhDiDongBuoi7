import 'package:flutter/material.dart';
// import 'package:nguyenchithanh_baiitaptuoan7/view/v_sanpham.dart';

// import 'view/v_sinhvien.dart';
// import 'view/v_todo.dart';
// import 'view/v_sanpham.dart';
// import 'view/v_chitieu.dart';
import 'view/v_taikhoan.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản lý sinh viên SQLite',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // home: const SinhVienListScreen00(),
      home: const AuthScreen(),
    );
  }
}