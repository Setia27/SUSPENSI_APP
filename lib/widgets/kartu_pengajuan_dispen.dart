import 'package:flutter/material.dart';

import '../models/dispen_model.dart';
import '../services/pdf/pdf_dispen_formatter.dart';

import 'package:url_launcher/url_launcher.dart';

class KartuPengajuanDispen extends StatelessWidget {
  final PengajuanDispenModel item;
  final VoidCallback onCetakPdf;
  final VoidCallback onUploadPdf;
  final VoidCallback onKirimWa;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  const KartuPengajuanDispen({
    super.key,
    required this.item,
    required this.onCetakPdf,
    required this.onUploadPdf,
    required this.onKirimWa,
    required this.onEdit,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final warnaStatus = item.status == 'SELESAI'
        ? Colors.green
        : (item.status == 'DIPROSES' ? Colors.blue : Colors.orange);
    final tglPelaksanaan = PdfDispenFormatter.bersihkanFormatTanggal(
      item.tanggalPelaksanaan,
    );
    final tglAju = PdfDispenFormatter.bersihkanFormatTanggal(item.tanggalAju);
    final tglSurat = PdfDispenFormatter.bersihkanFormatTanggal(
      item.tanggalSurat,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.tujuanKegiatan,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    item.status,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  backgroundColor: warnaStatus,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Waktu: ${item.hariPelaksanaan}, $tglPelaksanaan (${item.pukul})',
            ),
            Text('Tempat: ${item.tempat}'),
            Text('Pemohon WA: ${item.noHp} • Diajukan: $tglAju'),
            Text(
              'Peserta (${item.daftarSiswa.length} siswa): ${item.daftarSiswa.map((s) => s.nama).join(", ")}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            if (item.nomorSurat.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Nomor Surat: 422/${item.nomorSurat}/SMAN1LBG-CADISDIKWIL.VI/... ($tglSurat)',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const Divider(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: onCetakPdf,
                  icon: const Icon(Icons.picture_as_pdf, size: 17),
                  label: const Text('Input No. Surat & Cetak PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                  ),
                ),

                OutlinedButton.icon(
                  onPressed: onUploadPdf,
                  icon: const Icon(
                    Icons.upload_file,
                    size: 17,
                    color: Colors.teal,
                  ),
                  label: const Text('Upload PDF TTE/Basah'),
                ),

                ElevatedButton.icon(
                  onPressed: onKirimWa,
                  icon: const Icon(Icons.send, size: 17),
                  label: const Text('Kirim PDF ke WA Siswa'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                  ),
                ),

                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                ),

                OutlinedButton.icon(
                  onPressed: onHapus,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 17,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
                // Tambahkan tombol ini di dalam Wrap / Row deretan tombol aksi Anda:
                if (item.linkPdfTtd.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () async {
                      final uri = Uri.tryParse(item.linkPdfTtd);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Tautan PDF tidak valid.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.picture_as_pdf,
                      size: 17,
                      color: Colors.deepPurple,
                    ),
                    label: const Text(
                      'Lihat PDF',
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.deepPurple),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
