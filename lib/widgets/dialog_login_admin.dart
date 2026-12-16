import 'package:flutter/material.dart';
import '../pages/admin_dispen_page.dart';
import '../widgets/lebah_loading_dialog.dart'; // Sesuaikan path folder Anda

class DialogLoginAdmin {
  static void show(BuildContext context) {
    final passCtrl = TextEditingController();

    Future<void> submit(BuildContext ctx) async {
      if (passCtrl.text.trim() == 'admin123') {
        // 1. Tutup dialog input password terlebih dahulu
        Navigator.pop(ctx);

        // 2. Tampilkan animasi loading lebah
        LebahLoadingDialog.show(
          context,
          title: 'Memverifikasi Akses...',
          subtitle: 'Membuka halaman Admin Kesiswaan / TU',
        );

        // 3. Beri jeda transisi singkat agar animasi terlihat mulus
        await Future.delayed(const Duration(milliseconds: 700));

        if (!context.mounted) return;

        // 4. Tutup dialog loading lalu pindah ke halaman admin
        LebahLoadingDialog.hide(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminDispenPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password Admin salah!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Login Admin Kesiswaan / TU'),
        content: TextField(
          controller: passCtrl,
          obscureText: true,
          onSubmitted: (_) => submit(ctx),
          decoration: const InputDecoration(
            labelText: 'Password Admin',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => submit(ctx),
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}
