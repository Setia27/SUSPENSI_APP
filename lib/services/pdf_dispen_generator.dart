import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/dispen_model.dart';

class PdfDispenGenerator {
  static String _bulanRomawi(int month) {
    const romawi = [
      '',
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'X',
      'XI',
      'XII',
    ];
    return romawi[month];
  }

  static String formatNomorLengkap(String nomorUrut, DateTime tgl) {
    final urut = nomorUrut.trim().isEmpty ? '....' : nomorUrut.trim();
    return '422/$urut/SMAN1LBG-CADISDIKWIL.VI/${_bulanRomawi(tgl.month)}/${tgl.year}';
  }

  static String bersihkanFormatTanggal(String raw) {
    if (!raw.contains('GMT')) return raw;
    try {
      final parts = raw.split(' ');
      const mapBulan = {
        'Jan': 'Januari',
        'Feb': 'Februari',
        'Mar': 'Maret',
        'Apr': 'April',
        'May': 'Mei',
        'Jun': 'Juni',
        'Jul': 'Juli',
        'Aug': 'Agustus',
        'Sep': 'September',
        'Oct': 'Oktober',
        'Nov': 'November',
        'Dec': 'Desember',
      };
      if (parts.length >= 4) {
        final tgl = int.parse(parts[2]);
        final bln = mapBulan[parts[1]] ?? parts[1];
        final thn = parts[3];
        return '$tgl $bln $thn';
      }
    } catch (_) {}
    return raw;
  }

  static Future<Uint8List> generate({
    required PengajuanDispenModel data,
    required String nomorUrut,
    required String tanggalSuratTeks,
    required DateTime tanggalObj,
    required bool isTte,
  }) async {
    final pdf = pw.Document();

    // Menggunakan Font Times bawaan PDF agar bebas error asset font
    final theme = pw.ThemeData.withFont(
      base: pw.Font.times(),
      bold: pw.Font.timesBold(),
      italic: pw.Font.timesItalic(),
    );

    pw.MemoryImage? logoJabar;
    try {
      final logoJabarBytes = (await rootBundle.load(
        'assets/images/logo_disdik.png',
      )).buffer.asUint8List();
      logoJabar = pw.MemoryImage(logoJabarBytes);
    } catch (_) {}

    pw.MemoryImage? logoBsre;
    try {
      final bsreBytes = (await rootBundle.load(
        'assets/images/logo_tte_kcd.png',
      )).buffer.asUint8List();
      logoBsre = pw.MemoryImage(bsreBytes);
    } catch (_) {}

    final nomorLengkap = formatNomorLengkap(nomorUrut, tanggalObj);
    final tglPelaksanaanBersih = bersihkanFormatTanggal(
      data.tanggalPelaksanaan,
    );
    final bool pakaiLampiran = data.daftarSiswa.length > 1;
    final SiswaModel? siswaTunggal = data.daftarSiswa.length == 1
        ? data.daftarSiswa.first
        : null;

    // HALAMAN 1: SURAT DISPENSASI UTAMA
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 50, vertical: 34),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _buildKopSurat(logoJabar),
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
            _buildRowInfo('Nama', 'Ani Karolina, S.Pd., M.Pd'),
            _buildRowInfo('NIP', '198806302011012001'),
            _buildRowInfo('Pangkat', 'Penata Tk. I, III/d'),
            _buildRowInfo('Jabatan', 'Kepala Sekolah'),
            _buildRowInfo('Unit Kerja', 'SMA Negeri 1 Lembang'),
            pw.SizedBox(height: 12),
            pw.Text(
              'Dengan ini memberikan dispensasi kepada:',
              style: const pw.TextStyle(fontSize: 11.5),
            ),
            pw.SizedBox(height: 8),
            _buildRowInfo(
              'Nama',
              pakaiLampiran ? 'Terlampir' : (siswaTunggal?.nama ?? '-'),
              italicValue: pakaiLampiran,
            ),
            _buildRowInfo(
              'NIS/NISN',
              pakaiLampiran
                  ? 'Terlampir'
                  : '${siswaTunggal?.nis ?? "-"} / ${siswaTunggal?.nisn ?? "-"}',
              italicValue: pakaiLampiran,
            ),
            _buildRowInfo(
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
            _buildRowInfo('Hari', data.hariPelaksanaan),
            _buildRowInfo('Tanggal', tglPelaksanaanBersih),
            _buildRowInfo('Pukul', data.pukul),
            _buildRowInfo('Tempat', data.tempat),
            pw.SizedBox(height: 14),
            pw.Text(
              'Demikian surat dispensasi ini kami buat, semoga dapat menjadi bahan pertimbangan.\nAtas perhatian Bapak/Ibu, kami ucapkan terima kasih.',
              style: const pw.TextStyle(fontSize: 11.5, lineSpacing: 2),
            ),
            pw.SizedBox(height: 22),
            _buildBlokTtd(tanggalSuratTeks, isTte, logoBsre),
          ],
        ),
      ),
    );

    // HALAMAN 2: LAMPIRAN DAFTAR PESERTA KEGIATAN (Jika > 1 siswa, maksimal 30 baris)
    if (pakaiLampiran) {
      final daftarTerbatas = data.daftarSiswa.take(30).toList();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          margin: const pw.EdgeInsets.symmetric(horizontal: 50, vertical: 34),
          build: (context) => pw.Column(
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
              _buildRowInfo('Nomor Surat', nomorLengkap, labelWidth: 95),
              _buildRowInfo('Tanggal', tanggalSuratTeks, labelWidth: 95),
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
                      _cellTabel('NO', bold: true, center: true),
                      _cellTabel('NAMA SISWA', bold: true, center: true),
                      _cellTabel('NISN / NIS', bold: true, center: true),
                      _cellTabel('KELAS', bold: true, center: true),
                    ],
                  ),
                  ...List.generate(daftarTerbatas.length, (i) {
                    final s = daftarTerbatas[i];
                    return pw.TableRow(
                      children: [
                        _cellTabel('${i + 1}', center: true),
                        _cellTabel(s.nama.toUpperCase()),
                        _cellTabel('${s.nisn} / ${s.nis}', center: true),
                        _cellTabel(s.kelas.toUpperCase(), center: true),
                      ],
                    );
                  }),
                ],
              ),
              pw.SizedBox(height: 22),
              _buildBlokTtd(tanggalSuratTeks, isTte, logoBsre),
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

  static pw.Widget _buildKopSurat(pw.MemoryImage? logoJabar) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logoJabar != null) ...[
              pw.Image(logoJabar, width: 66, height: 72),
              pw.SizedBox(width: 12),
            ],
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.Text(
                    'PEMERINTAH DAERAH PROVINSI JAWA BARAT',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'DINAS PENDIDIKAN',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'SMA NEGERI 1 LEMBANG',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Jalan Maribaya Nomor 68 Telepon (022) 2786978 Lembang - 40391',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                  pw.Text(
                    'Website: www.sman1lembang.sch.id  E-mail: smansatulembang@gmail.com',
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Container(height: 2.2, color: PdfColors.black),
        pw.SizedBox(height: 1.5),
        pw.Container(height: 0.8, color: PdfColors.black),
      ],
    );
  }

  static pw.Widget _buildRowInfo(
    String label,
    String value, {
    double labelWidth = 115,
    bool boldValue = false,
    bool italicValue = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(left: 18, bottom: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: labelWidth,
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 11.5)),
          ),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 11.5)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 11.5,
                fontWeight: boldValue
                    ? pw.FontWeight.bold
                    : pw.FontWeight.normal,
                fontStyle: italicValue
                    ? pw.FontStyle.italic
                    : pw.FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _cellTabel(
    String text, {
    bool bold = false,
    bool center = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
      child: pw.Text(
        text,
        textAlign: center ? pw.TextAlign.center : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 10.5,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _buildBlokTtd(
    String tanggalSuratTeks,
    bool isTte,
    pw.MemoryImage? logoBsre,
  ) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.SizedBox(
        width: 245,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Lembang, $tanggalSuratTeks',
              style: const pw.TextStyle(fontSize: 11.5),
            ),
            pw.Text(
              'Kepala Sekolah,',
              style: const pw.TextStyle(fontSize: 11.5),
            ),
            pw.SizedBox(height: 6),
            if (isTte)
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(width: 0.7, color: PdfColors.grey700),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  children: [
                    if (logoBsre != null) ...[
                      pw.Image(logoBsre, width: 32, height: 32),
                      pw.SizedBox(width: 8),
                    ],
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Ditandatangani secara elektronik oleh :',
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                          pw.Text(
                            'KEPALA SMA NEGERI 1 LEMBANG',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.SizedBox(height: 8),
                          pw.Text(
                            'ANI KAROLINA, S.Pd., M.Pd.',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            'Penata Tk.I, III/d',
                            style: const pw.TextStyle(fontSize: 8.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              pw.SizedBox(height: 46),
              pw.Text(
                'ANI KAROLINA, S.Pd., M.Pd.',
                style: pw.TextStyle(
                  fontSize: 11.5,
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              pw.Text(
                'Penata Tk. I, III/d',
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.Text(
                'NIP. 198806302011012001',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
