import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../models/dispen_model.dart';
import 'pdf_dispen_formatter.dart';
import 'pdf_dispen_section.dart';

class PdfDispenGenerator {
  static Future<pw.MemoryImage?> _loadFirstAsset(List<String> paths) async {
    for (final path in paths) {
      try {
        final bytes = (await rootBundle.load(path)).buffer.asUint8List();
        return pw.MemoryImage(bytes);
      } catch (_) {}
    }
    return null;
  }

  static Future<Uint8List> generate({
    required PengajuanDispenModel data,
    required String nomorUrut,
    required String tanggalSuratTeks,
    required DateTime tanggalObj,
    required bool isTte,
  }) async {
    final pdf = pw.Document();
    final theme = pw.ThemeData.withFont(
      base: pw.Font.times(),
      bold: pw.Font.timesBold(),
      italic: pw.Font.timesItalic(),
    );

    final logoJabar = await _loadFirstAsset([
      'assets/images/logo_jabar.png',
      'assets/images/logo_disdik.png',
      'assets/images/logo_jabar.jpg',
    ]);

    final logoBsre = await _loadFirstAsset([
      'assets/images/logo_bsre.png',
      'assets/images/logo_tte_kcd.png',
    ]);

    final nomorLengkap = PdfDispenFormatter.formatNomorLengkap(
      nomorUrut,
      tanggalObj,
    );
    final tglPelaksanaanBersih = PdfDispenFormatter.bersihkanFormatTanggal(
      data.tanggalPelaksanaan,
    );
    final bool pakaiLampiran = data.daftarSiswa.length > 1;
    final SiswaModel? siswaTunggal = data.daftarSiswa.length == 1
        ? data.daftarSiswa.first
        : null;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 50, vertical: 34),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            PdfDispenSections.buildKopSurat(logoJabar),
            pw.SizedBox(height: 16),
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(
                    'SURAT DISPENSASI',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Nomor: $nomorLengkap',
                    style: const pw.TextStyle(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Berdasarkan surat Permohonan Dispensasi tanggal $tanggalSuratTeks perihal Permohonan Dispensasi, untuk itu saya:',
              style: const pw.TextStyle(fontSize: 11.5, lineSpacing: 2),
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 10),
            PdfDispenSections.buildRowInfo(
              'Nama',
              'Ani Karolina, S.Pd., M.Pd.',
            ),
            PdfDispenSections.buildRowInfo('NIP', '198806302011012001'),
            PdfDispenSections.buildRowInfo('Pangkat', 'Penata Tk. I, III/d'),
            PdfDispenSections.buildRowInfo('Jabatan', 'Kepala Sekolah'),
            PdfDispenSections.buildRowInfo(
              'Unit Kerja',
              'SMA Negeri 1 Lembang',
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Dengan ini memberikan dispensasi kepada:',
              style: const pw.TextStyle(fontSize: 11.5),
            ),
            pw.SizedBox(height: 8),
            PdfDispenSections.buildRowInfo(
              'Nama',
              pakaiLampiran ? 'Terlampir' : (siswaTunggal?.nama ?? '-'),
              italicValue: pakaiLampiran,
            ),
            PdfDispenSections.buildRowInfo(
              'NIS/NISN',
              pakaiLampiran
                  ? 'Terlampir'
                  : '${siswaTunggal?.nis ?? "-"} / ${siswaTunggal?.nisn ?? "-"}',
              italicValue: pakaiLampiran,
            ),
            PdfDispenSections.buildRowInfo(
              'Kelas',
              pakaiLampiran ? 'Terlampir' : (siswaTunggal?.kelas ?? '-'),
              italicValue: pakaiLampiran,
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Untuk mengikuti kegiatan ${data.tujuanKegiatan} yang akan diselenggarakan pada:',
              style: const pw.TextStyle(fontSize: 11.5, lineSpacing: 2),
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 8),
            PdfDispenSections.buildRowInfo('Hari', data.hariPelaksanaan),
            PdfDispenSections.buildRowInfo('Tanggal', tglPelaksanaanBersih),
            PdfDispenSections.buildRowInfo('Pukul', data.pukul),
            PdfDispenSections.buildRowInfo('Tempat', data.tempat),
            pw.SizedBox(height: 14),
            pw.Text(
              'Demikian surat dispensasi ini kami buat, semoga dapat menjadi bahan pertimbangan.\nAtas perhatian Bapak/Ibu, kami ucapkan terima kasih.',
              style: const pw.TextStyle(fontSize: 11.5, lineSpacing: 2),
            ),
            pw.SizedBox(height: 22),
            PdfDispenSections.buildBlokTtd(tanggalSuratTeks, isTte, logoBsre),
          ],
        ),
      ),
    );

    if (pakaiLampiran) {
      final daftarTerbatas = data.daftarSiswa.take(30).toList();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          margin: const pw.EdgeInsets.symmetric(horizontal: 50, vertical: 34),
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'Lampiran',
                style: pw.TextStyle(
                  fontSize: 11.5,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              PdfDispenSections.buildRowInfo(
                'Nomor Surat',
                nomorLengkap,
                labelWidth: 95,
              ),
              PdfDispenSections.buildRowInfo(
                'Tanggal',
                tanggalSuratTeks,
                labelWidth: 95,
              ),
              pw.SizedBox(height: 14),
              pw.Center(
                child: pw.Text(
                  'DAFTAR PESERTA KEGIATAN',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(width: 0.8),
                columnWidths: {
                  0: const pw.FixedColumnWidth(32),
                  1: const pw.FlexColumnWidth(3.4),
                  2: const pw.FlexColumnWidth(2.4),
                  3: const pw.FlexColumnWidth(1.6),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey200,
                    ),
                    children: [
                      PdfDispenSections.cellTabel(
                        'NO',
                        bold: true,
                        center: true,
                      ),
                      PdfDispenSections.cellTabel(
                        'NAMA SISWA',
                        bold: true,
                        center: true,
                      ),
                      PdfDispenSections.cellTabel(
                        'NISN / NIS',
                        bold: true,
                        center: true,
                      ),
                      PdfDispenSections.cellTabel(
                        'KELAS',
                        bold: true,
                        center: true,
                      ),
                    ],
                  ),
                  ...List.generate(daftarTerbatas.length, (i) {
                    final s = daftarTerbatas[i];
                    return pw.TableRow(
                      children: [
                        PdfDispenSections.cellTabel('${i + 1}', center: true),
                        PdfDispenSections.cellTabel(s.nama.toUpperCase()),
                        PdfDispenSections.cellTabel(
                          '${s.nisn} / ${s.nis}',
                          center: true,
                        ),
                        PdfDispenSections.cellTabel(
                          s.kelas.toUpperCase(),
                          center: true,
                        ),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 22),
              PdfDispenSections.buildBlokTtd(tanggalSuratTeks, isTte, logoBsre),
            ],
          ),
        ),
      );
    }

    return pdf.save();
  }

  static Future<void> downloadOrPrint(Uint8List bytes, String fileName) async {
    await Printing.layoutPdf(
      name: fileName,
      onLayout: (PdfPageFormat format) async => bytes,
    );
  }
}
