import 'package:flutter/material.dart';

class HasilDialogCetak {
  final String nomorUrut;
  final DateTime tanggalSurat;
  final bool isTte;

  const HasilDialogCetak({
    required this.nomorUrut,
    required this.tanggalSurat,
    required this.isTte,
  });

  String get modeLabel => isTte ? 'TTE' : 'MANUAL';
}

class DialogNomorCetak {
  static String formatTanggalIndonesia(DateTime dt) {
    const bulan = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  static Future<HasilDialogCetak?> show(
    BuildContext context, {
    required String nomorAwal,
  }) {
    final nomorCtrl = TextEditingController(text: nomorAwal);
    DateTime tglSurat = DateTime.now();

    return showDialog<HasilDialogCetak>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Input Nomor Surat & Pilih Jenis TTD'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nomorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Urut Surat (contoh: 0938)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: tglSurat,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setDlg(() => tglSurat = picked);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Tanggal Surat: ${formatTanggalIndonesia(tglSurat)}',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih format tanda tangan untuk dicetak:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(
                    ctx,
                    HasilDialogCetak(
                      nomorUrut: nomorCtrl.text.trim(),
                      tanggalSurat: tglSurat,
                      isTte: false,
                    ),
                  ),
                  icon: const Icon(Icons.draw),
                  label: const Text('Simpan & Cetak PDF (TTD Manual / Basah)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(
                    ctx,
                    HasilDialogCetak(
                      nomorUrut: nomorCtrl.text.trim(),
                      tanggalSurat: tglSurat,
                      isTte: true,
                    ),
                  ),
                  icon: const Icon(Icons.verified_user),
                  label: const Text('Simpan & Cetak PDF (TTE Elektronik)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
