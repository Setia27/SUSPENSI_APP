import 'package:flutter/material.dart';
import '../pages/admin_dispen_page.dart';

class DialogLoginAdmin {
  static void show(BuildContext context) {
    final passCtrl = TextEditingController();

    void submit(BuildContext ctx) {
      if (passCtrl.text.trim() == 'admin123') {
        Navigator.pop(ctx);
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
