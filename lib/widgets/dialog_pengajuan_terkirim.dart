import 'package:flutter/material.dart';

class DialogPengajuanTerkirim {
  static void show(
    BuildContext context, {
    required VoidCallback onSelesai,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_lebah.gif',
              width: 85,
              height: 85,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 64,
              ),
            ),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 22),
                SizedBox(width: 6),
                Text(
                  'Pengajuan Terkirim',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ],
        ),
        content: const Text(
          'Permohonan Surat Dispensasi Anda telah masuk ke antrean Admin. File PDF akan dikirimkan ke nomor WhatsApp setelah ditandatangani.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onSelesai();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }
}
