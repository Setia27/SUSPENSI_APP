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

  static Future<void> kirimDispen(PengajuanDispenModel item) async {
    final hp = normalizeId(item.noHp);
    final tgl = PdfDispenFormatter.bersihkanFormatTanggal(item.tanggalPelaksanaan);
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

    if (kIsWeb) {
      // JIKA DIBUKA DI WEB (Browser Laptop / Browser HP):
      // Menggunakan tab khusus 'tab_wa_sekolah' agar tidak menumpuk banyak tab baru
      final webWaUrl = Uri.https('https://whatsapp.com', '/send', {
        'phone': hp,
        'text': pesan,
      });
      await launchUrl(
        webWaUrl,
        webOnlyWindowName: 'tab_wa_sekolah',
      );
    } else {
      // JIKA DIBUKA DI APLIKASI HP (Android / iOS):
      // Langsung membuka aplikasi WhatsApp yang terinstal di HP
      final mobileWaUrl = Uri.https('wa.me', '/$hp', {'text': pesan});
      await launchUrl(
        mobileWaUrl,
        mode: LaunchMode.externalApplication,
      );
    }
  }
}
