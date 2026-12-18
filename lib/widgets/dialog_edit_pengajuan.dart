import 'package:flutter/material.dart';

import '../models/dispen_model.dart';
import '../services/pdf/pdf_dispen_formatter.dart';
import '../utils/date_picker_helper.dart';

class HasilEditPengajuan {
  final String noHp;
  final String tujuanKegiatan;
  final String hariPelaksanaan;
  final String tanggalPelaksanaan;
  final String pukul;
  final String tempat;
  final List<SiswaModel> daftarSiswa;

  const HasilEditPengajuan({
    required this.noHp,
    required this.tujuanKegiatan,
    required this.hariPelaksanaan,
    required this.tanggalPelaksanaan,
    required this.pukul,
    required this.tempat,
    required this.daftarSiswa,
  });
}

class DialogEditPengajuan {
  static Future<HasilEditPengajuan?> show(
    BuildContext context,
    PengajuanDispenModel item,
  ) {
    final tujuanCtrl = TextEditingController(text: item.tujuanKegiatan);
    final hariCtrl = TextEditingController(text: item.hariPelaksanaan);
    final tglCtrl = TextEditingController(
      text: PdfDispenFormatter.bersihkanFormatTanggal(item.tanggalPelaksanaan),
    );
    final pukulCtrl = TextEditingController(text: item.pukul);
    final tempatCtrl = TextEditingController(text: item.tempat);
    final noHpCtrl = TextEditingController(text: item.noHp);
    final peserta = List<SiswaModel>.from(item.daftarSiswa);

    return showDialog<HasilEditPengajuan>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Edit Pengajuan Dispensasi'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: tujuanCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tujuan Kegiatan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: hariCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Hari',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: tglCtrl,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_month),
                          ),
                          onTap: () async {
                            final now = DateTime.now();
                            final picked =
                                await DatePickerHelper.pilihRentangTanggal(
                              ctx,
                              initialRange: DateTimeRange(start: now, end: now),
                            );

                            if (picked != null) {
                              const daftarHari = [
                                'Senin',
                                'Selasa',
                                'Rabu',
                                'Kamis',
                                'Jumat',
                                'Sabtu',
                                'Minggu',
                              ];
                              const daftarBulan = [
                                '',
                                'Januari',
                                'Februari',
                                'Maret',
                                'April',
                                'Mei',
                                'Juni',
                                'Juli',
                                'Agustus',
                                'September',
                                'Oktober',
                                'November',
                                'Desember',
                              ];

                              String formatIndo(DateTime d) =>
                                  '${d.day} ${daftarBulan[d.month]} ${d.year}';

                              final hariMulai =
                                  daftarHari[picked.start.weekday - 1];
                              final hariSelesai =
                                  daftarHari[picked.end.weekday - 1];

                              setDlg(() {
                                hariCtrl.text = (picked.start == picked.end)
                                    ? hariMulai
                                    : '$hariMulai s.d. $hariSelesai';

                                tglCtrl.text = (picked.start == picked.end)
                                    ? formatIndo(picked.start)
                                    : '${formatIndo(picked.start)} s.d. ${formatIndo(picked.end)}';
                              });
                            }
                          },
                        ),
                      ),
                    ], // <-- Penutup children Row yang tadi terhapus
                  ), // <-- Penutup Row yang tadi terhapus
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pukulCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Pukul',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: noHpCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'No. WA Pemohon',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: tempatCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Tempat',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Peserta (${peserta.length} siswa)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List.generate(peserta.length, (i) {
                      final s = peserta[i];
                      return InputChip(
                        label: Text('${s.nama} (${s.kelas})'),
                        onDeleted: peserta.length <= 1
                            ? null
                            : () => setDlg(() => peserta.removeAt(i)),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (tujuanCtrl.text.trim().isEmpty ||
                    tempatCtrl.text.trim().isEmpty ||
                    noHpCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Tujuan, tempat, dan nomor WA wajib diisi.',
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  ctx,
                  HasilEditPengajuan(
                    noHp: noHpCtrl.text.trim(),
                    tujuanKegiatan: tujuanCtrl.text.trim(),
                    hariPelaksanaan: hariCtrl.text.trim(),
                    tanggalPelaksanaan: tglCtrl.text.trim(),
                    pukul: pukulCtrl.text.trim(),
                    tempat: tempatCtrl.text.trim(),
                    daftarSiswa: peserta,
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
