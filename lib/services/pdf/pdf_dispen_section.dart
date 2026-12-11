import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfDispenSections {
  static pw.Widget buildKopSurat(pw.MemoryImage? logoJabar) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logoJabar != null) ...[
              pw.Image(logoJabar, width: 62, height: 68),
              pw.SizedBox(width: 12),
            ],
            pw.Expanded(
              child: pw.Column(
                children: [
                  pw.Text(
                    'PEMERINTAH DAERAH PROVINSI JAWA BARAT',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'DINAS PENDIDIKAN',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'CABANG DINAS PENDIDIKAN WILAYAH VI',
                    style: pw.TextStyle(
                      fontSize: 11.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'SMA NEGERI 1 LEMBANG',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    'Jalan Maribaya Nomor 68 Telepon (022) 2786978 Lembang - 40391',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                  pw.Text(
                    'Website: www.sman1lembang.sch.id  E-mail: sman1_lembang@yahoo.co.id',
                    style: const pw.TextStyle(fontSize: 9.5),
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

  static pw.Widget buildRowInfo(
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
                fontWeight: boldValue ? pw.FontWeight.bold : pw.FontWeight.normal,
                fontStyle: italicValue ? pw.FontStyle.italic : pw.FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget cellTabel(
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

  static pw.Widget buildBlokTtd(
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
            pw.Text('Kepala Sekolah,', style: const pw.TextStyle(fontSize: 11.5)),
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
                            'ASEP KURNIAWAN, S.Si., M.Pd.',
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                            'Penata Tk.I',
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
                'ASEP KURNIAWAN, S.Si., M.Pd.',
                style: pw.TextStyle(
                  fontSize: 11.5,
                  fontWeight: pw.FontWeight.bold,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
              pw.Text('Penata Tk. I', style: const pw.TextStyle(fontSize: 11)),
              pw.Text(
                'NIP. 197901112006041006',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
