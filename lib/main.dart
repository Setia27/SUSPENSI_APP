import 'package:flutter/material.dart';
import 'pages/home_pengajuan_page.dart';

void main() {
  runApp(const DispenApp());
}

class DispenApp extends StatelessWidget {
  const DispenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Dispensasi Siswa - SMAN 1 Lembang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
        useMaterial3: true,
      ),
      home: const HomePengajuanPage(),
    );
  }
}