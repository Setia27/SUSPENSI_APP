import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';

import '../models/dispen_model.dart';
import '../services/pdf/pdf_dispen_formatter.dart';

class WaHelper {
  static String normalizeId(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) return '62${digits.substring(1)}';
    if (digits.startsWith('8')) return '62$digits';
    return digits;
  }

  // Mengembalikan null jika berhasil, atau pesan error (String) jika gagal
  static Future<String?> kirimDispen(PengajuanDispenModel item) async {
    final hp = normalizeId(item.noHp);

    // Validasi: Nomor kosong atau terlalu pendek (minimal 10 digit setelah format 62)
    if (hp.isEmpty || hp.length < 10 || !hp.startsWith('62')) {
      return 'Nomor WhatsApp siswa kosong atau formatnya tidak valid (${item.noHp}).';
    }

    final tgl = PdfDispenFormatter.bersihkanFormatTanggal(
      item.tanggalPelaksanaan,
    );
    final link = item.linkPdfTtd.isNotEmpty
        ? item.linkPdfTtd
        : '(Silakan ambil berkas fisik di TU)';

    final pesan =
        'Assalamualaikum Wr. Wb.\n'
        'Permohonan *Surat Dispensasi Siswa SMA Negeri 1 Lembang* telah disetujui dan diterbitkan.\n\n'
        '• *Kegiatan:* ${item.tujuanKegiatan}\n'
        '• *Hari / Tanggal:* ${item.hariPelaksanaan}, $tgl\n'
        '• *Jumlah Peserta:* ${item.daftarSiswa.length} siswa\n'
        '• *Unduh Berkas PDF:* $link\n\n'
        'Terima kasih.';

    try {
      if (kIsWeb) {
        final webWaUrl = Uri.https('api.whatsapp.com', '/send', {
          'phone': hp,
          'text': pesan,
        });

        final launched = await launchUrl(
          webWaUrl,
          webOnlyWindowName: 'tab_wa_sekolah',
        );
        if (!launched) return 'Gagal membuka tab WhatsApp di browser.';
      } else {
        final mobileWaUrl = Uri.https('wa.me', '/$hp', {'text': pesan});
        final launched = await launchUrl(
          mobileWaUrl,
          mode: LaunchMode.externalApplication,
        );
        if (!launched) return 'Aplikasi WhatsApp tidak ditemukan di perangkat.';
      }
      return null; // Sukses
    } catch (e) {
      return 'Terjadi kesalahan saat membuka WhatsApp: $e';
    }
  }
}
