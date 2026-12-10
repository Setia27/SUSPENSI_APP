import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/dispen_model.dart';
import '../services/dispen_api_service.dart';
import '../services/pdf_dispen_generator.dart';

class AdminDispenPage extends StatefulWidget {
  const AdminDispenPage({super.key});

  @override
  State<AdminDispenPage> createState() => _AdminDispenPageState();
}

class _AdminDispenPageState extends State<AdminDispenPage> {
  List<PengajuanDispenModel> _daftarPengajuan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final res = await DispenApiService.fetchAllData();
      if (mounted) {
        setState(() {
          _daftarPengajuan = res.pengajuan;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get _jumlahMenunggu =>
      _daftarPengajuan.where((p) => p.status == 'MENUNGGU').length;

  String _formatTanggalIndonesia(DateTime dt) {
    const bulan = [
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
    return '${dt.day} ${bulan[dt.month]} ${dt.year}';
  }

  Future<void> _prosesNomorDanCetakPdf(
    PengajuanDispenModel item, {
    required bool defaultTte,
  }) async {
    final nomorCtrl = TextEditingController(text: item.nomorSurat);
    DateTime tglSurat = DateTime.now();

    // Mengembalikan 'MANUAL', 'TTE', atau null (jika batal)
    final String? modeCetak = await showDialog<String>(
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
                    final p = await showDatePicker(
                      context: ctx,
                      initialDate: tglSurat,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (p != null) setDlg(() => tglSurat = p);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Tanggal Surat: ${_formatTanggalIndonesia(tglSurat)}',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih format tanda tangan untuk dicetak:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx, 'MANUAL'),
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
                  onPressed: () => Navigator.pop(ctx, 'TTE'),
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
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );

    if (modeCetak == null) return;
    final bool isTte = modeCetak == 'TTE';

        if (!mounted) return;
    // Tampilkan Dialog Loading Cetak PDF dengan logo_lebah.gif
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo_lebah.gif',
                  width: 85,
                  height: 85,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const CircularProgressIndicator(
                    color: Color(0xFF1D4ED8),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Menyiapkan Surat Dispensasi PDF',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Menyimpan nomor surat & menyusun format ${isTte ? "TTE Elektronik" : "TTD Manual"}...',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final tglTeks = _formatTanggalIndonesia(tglSurat);
      await DispenApiService.simpanNomorSurat(
        idPengajuan: item.idPengajuan,
        nomorSurat: nomorCtrl.text.trim(),
        tanggalSurat: tglTeks,
      );

      final pdfBytes = await PdfDispenGenerator.generate(
        data: item,
        nomorUrut: nomorCtrl.text.trim(),
        tanggalSuratTeks: tglTeks,
        tanggalObj: tglSurat,
        isTte: isTte,
      );

      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pop(); // Tutup dialog loading
      }

      await PdfDispenGenerator.downloadOrPrint(
        pdfBytes,
        'SURAT_DISPEN_${nomorCtrl.text.trim()}_$modeCetak.pdf',
      );
      _fetchData();
    } catch (e) {
      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pop(); // Tutup dialog loading jika error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencetak PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _uploadPdfTtd(PengajuanDispenModel item) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (files.isEmpty) return;

    if (!mounted) return;
    // Tampilkan Dialog Loading dengan logo_lebah.gif saat upload PDF
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo_lebah.gif',
                  width: 85,
                  height: 85,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      const CircularProgressIndicator(color: Color(0xFF0F766E)),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mengunggah Berkas PDF Resmi',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sedang menyimpan file ke Google Drive sekolah, mohon tunggu...',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final bytes = await files.first.readAsBytes();

      final res = await DispenApiService.uploadPdfTtd(
        idPengajuan: item.idPengajuan,
        pdfBytes: bytes,
        fileName: 'DISPEN_RESMI_${item.nomorSurat}_${item.idPengajuan}.pdf',
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // Tutup dialog loading

      if (res['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'PDF bertanda tangan berhasil diunggah & siap dikirim ke siswa!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        _fetchData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal mengunggah PDF'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan saat upload: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _kirimKeWhatsAppSiswa(PengajuanDispenModel item) async {
    String hp = item.noHp.replaceAll(RegExp(r'[^0-9]'), '');
    if (hp.startsWith('0')) hp = '62${hp.substring(1)}';

    final pesan = Uri.encodeComponent(
      'Assalamualaikum Wr. Wb.\n'
      'Permohonan *Surat Dispensasi Siswa SMA Negeri 1 Lembang* telah disetujui dan diterbitkan.\n\n'
      '• *Kegiatan:* ${item.tujuanKegiatan}\n'
      '• *Hari / Tanggal:* ${item.hariPelaksanaan}, ${PdfDispenGenerator.bersihkanFormatTanggal(item.tanggalPelaksanaan)}\n'
      '• *Jumlah Peserta:* ${item.daftarSiswa.length} siswa\n'
      '• *Unduh Berkas PDF:* ${item.linkPdfTtd.isNotEmpty ? item.linkPdfTtd : "(Silakan ambil berkas fisik di TU)"}\n\n'
      'Terima kasih.',
    );

    final waUrl = Uri.parse('https://wa.me/$hp?text=$pesan');
    await launchUrl(waUrl, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text('Dashboard Admin Surat Dispensasi'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Badge(
                label: Text('$_jumlahMenunggu Baru'),
                isLabelVisible: _jumlahMenunggu > 0,
                backgroundColor: Colors.red,
                child: IconButton(
                  icon: const Icon(Icons.notifications_active),
                  tooltip: 'Permintaan Baru Menunggu',
                  onPressed: _fetchData,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _daftarPengajuan.isEmpty
          ? const Center(
              child: Text('Belum ada permohonan surat dispensasi masuk.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _daftarPengajuan.length,
              itemBuilder: (context, index) {
                final item = _daftarPengajuan[index];
                final warnaStatus = item.status == 'SELESAI'
                    ? Colors.green
                    : (item.status == 'DIPROSES' ? Colors.blue : Colors.orange);

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                              backgroundColor: warnaStatus,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Waktu: ${item.hariPelaksanaan}, ${PdfDispenGenerator.bersihkanFormatTanggal(item.tanggalPelaksanaan)} (${item.pukul})',
                        ),
                        Text('Tempat: ${item.tempat}'),
                        Text(
                          'Pemohon WA: ${item.noHp} • Diajukan: ${PdfDispenGenerator.bersihkanFormatTanggal(item.tanggalAju)}',
                        ),
                        Text(
                          'Peserta (${item.daftarSiswa.length} siswa): ${item.daftarSiswa.map((s) => s.nama).join(", ")}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        if (item.nomorSurat.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Nomor Surat: 422/${item.nomorSurat}/SMAN1LBG-CADISDIKWIL.VI/... (${PdfDispenGenerator.bersihkanFormatTanggal(item.tanggalSurat)})',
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
                              onPressed: () => _prosesNomorDanCetakPdf(
                                item,
                                defaultTte: true,
                              ),
                              icon: const Icon(Icons.picture_as_pdf, size: 17),
                              label: const Text('Input No. Surat & Cetak PDF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1D4ED8),
                                foregroundColor: Colors.white,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _uploadPdfTtd(item),
                              icon: const Icon(
                                Icons.upload_file,
                                size: 17,
                                color: Colors.teal,
                              ),
                              label: const Text('Upload PDF TTE/Basah'),
                            ),

                            ElevatedButton.icon(
                              onPressed: () => _kirimKeWhatsAppSiswa(item),
                              icon: const Icon(Icons.send, size: 17),
                              label: const Text('Kirim PDF ke WA Siswa'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF16A34A),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
