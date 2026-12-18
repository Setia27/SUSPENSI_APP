import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/dispen_model.dart';
import '../services/dispen_api_service.dart';
import '../services/pdf/pdf_dispen_generator.dart';
import '../utils/wa_helper.dart';
import '../widgets/dialog_edit_pengajuan.dart';
import '../widgets/dialog_nomor_cetak.dart';
import '../widgets/kartu_pengajuan_dispen.dart';
import '../widgets/lebah_loading_dialog.dart';
import '../widgets/filter_status_dispen.dart';

class AdminDispenPage extends StatefulWidget {
  const AdminDispenPage({super.key});

  @override
  State<AdminDispenPage> createState() => _AdminDispenPageState();
}

class _AdminDispenPageState extends State<AdminDispenPage> {
  List<PengajuanDispenModel> _daftarPengajuan = [];
  bool _isLoading = true;
  String _statusFilter = 'SEMUA';
  final _searchCtrl = TextEditingController();
  String _kataKunci = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<PengajuanDispenModel> get _daftarTersaring {
    final q = _kataKunci.trim().toLowerCase();
    return _daftarPengajuan.where((p) {
      final cocokStatus =
          _statusFilter == 'SEMUA' ||
          p.status.trim().toUpperCase() == _statusFilter;
      if (!cocokStatus) return false;
      if (q.isEmpty) return true;

      final cocokSiswa = p.daftarSiswa.any(
        (s) =>
            s.nama.toLowerCase().contains(q) ||
            s.kelas.toLowerCase().contains(q) ||
            s.nisn.toLowerCase().contains(q),
      );
      return cocokSiswa ||
          p.tujuanKegiatan.toLowerCase().contains(q) ||
          p.nomorSurat.toLowerCase().contains(q) ||
          p.noHp.toLowerCase().contains(q) ||
          p.tempat.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);

    bool dialogTerbuka = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isLoading) {
        dialogTerbuka = true;
        LebahLoadingDialog.show(
          context,
          title: 'Memuat Data Pengajuan...',
          subtitle: 'Mengambil daftar surat dispensasi dari Spreadsheet...',
        );
      }
    });

    try {
      final res = await DispenApiService.fetchAllData();
      if (mounted) {
        setState(() {
          _daftarPengajuan = res.pengajuan;
        });
      }
    } catch (_) {
      // Biarkan tetap aman jika gagal mengambil data
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        if (dialogTerbuka) {
          LebahLoadingDialog.hide(context);
        }
      }
    }
  }

  int get _jumlahMenunggu =>
      _daftarPengajuan.where((p) => p.status == 'MENUNGGU').length;

  Future<void> _prosesNomorDanCetakPdf(PengajuanDispenModel item) async {
    final hasil = await DialogNomorCetak.show(
      context,
      nomorAwal: item.nomorSurat,
    );
    if (hasil == null || !mounted) return;

    LebahLoadingDialog.show(
      context,
      title: 'Menyiapkan Surat Dispensasi PDF',
      subtitle:
          'Menyimpan nomor surat & menyusun format ${hasil.isTte ? "TTE Elektronik" : "TTD Manual"}...',
    );

    try {
      final tglTeks = DialogNomorCetak.formatTanggalIndonesia(
        hasil.tanggalSurat,
      );
      await DispenApiService.simpanNomorSurat(
        idPengajuan: item.idPengajuan,
        nomorSurat: hasil.nomorUrut,
        tanggalSurat: tglTeks,
      );

      final pdfBytes = await PdfDispenGenerator.generate(
        data: item,
        nomorUrut: hasil.nomorUrut,
        tanggalSuratTeks: tglTeks,
        tanggalObj: hasil.tanggalSurat,
        isTte: hasil.isTte,
      );

      if (!mounted) return;
      LebahLoadingDialog.hide(context);

      await PdfDispenGenerator.downloadOrPrint(
        pdfBytes,
        'SURAT_DISPEN_${hasil.nomorUrut}_${hasil.modeLabel}.pdf',
      );
      _fetchData();
    } catch (e) {
      if (!mounted) return;
      LebahLoadingDialog.hide(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mencetak PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadPdfTtd(PengajuanDispenModel item) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (files.isEmpty || !mounted) return;

    LebahLoadingDialog.show(
      context,
      title: 'Mengunggah Berkas PDF Resmi',
      subtitle:
          'Sedang menyimpan file ke Google Drive sekolah, mohon tunggu...',
      fallbackColor: const Color(0xFF0F766E),
    );

    try {
      final bytes = await files.first.readAsBytes();
      final res = await DispenApiService.uploadPdfTtd(
        idPengajuan: item.idPengajuan,
        pdfBytes: bytes,
        fileName: 'DISPEN_RESMI_${item.nomorSurat}_${item.idPengajuan}.pdf',
      );

      if (!mounted) return;
      LebahLoadingDialog.hide(context);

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
      if (!mounted) return;
      LebahLoadingDialog.hide(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan saat upload: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _editPengajuan(PengajuanDispenModel item) async {
    final hasil = await DialogEditPengajuan.show(context, item);
    if (hasil == null || !mounted) return;

    LebahLoadingDialog.show(
      context,
      title: 'Menyimpan Perubahan',
      subtitle: 'Memperbarui data pengajuan di Spreadsheet...',
    );

    try {
      final res = await DispenApiService.editPengajuan(
        idPengajuan: item.idPengajuan,
        noHp: hasil.noHp,
        tujuanKegiatan: hasil.tujuanKegiatan,
        hariPelaksanaan: hasil.hariPelaksanaan,
        tanggalPelaksanaan: hasil.tanggalPelaksanaan,
        pukul: hasil.pukul,
        tempat: hasil.tempat,
        daftarSiswa: hasil.daftarSiswa,
      );
      if (!mounted) return;
      LebahLoadingDialog.hide(context);

      final ok = res['status'] == 'success';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ??
                (ok ? 'Berhasil diperbarui' : 'Gagal memperbarui'),
          ),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
      if (ok) _fetchData();
    } catch (e) {
      if (!mounted) return;
      LebahLoadingDialog.hide(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengedit: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _hapusPengajuan(PengajuanDispenModel item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengajuan?'),
        content: Text(
          'Pengajuan "${item.tujuanKegiatan}" (${item.daftarSiswa.length} siswa) akan dihapus permanen dari Spreadsheet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    LebahLoadingDialog.show(
      context,
      title: 'Menghapus Pengajuan',
      subtitle: 'Menghapus baris data dari Spreadsheet...',
      fallbackColor: Colors.red,
    );

    try {
      final res = await DispenApiService.hapusPengajuan(item.idPengajuan);
      if (!mounted) return;
      LebahLoadingDialog.hide(context);

      final ok = res['status'] == 'success';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ?? (ok ? 'Pengajuan dihapus' : 'Gagal menghapus'),
          ),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
      if (ok) _fetchData();
    } catch (e) {
      if (!mounted) return;
      LebahLoadingDialog.hide(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
          : Column(
              children: [
                FilterStatusDispen(
                  semuaPengajuan: _daftarPengajuan,
                  statusAktif: _statusFilter,
                  onPilih: (status) => setState(() => _statusFilter = status),
                  searchController: _searchCtrl,
                  kataKunci: _kataKunci,
                  onCariBerubah: (val) => setState(() => _kataKunci = val),
                ),
                Expanded(
                  child: _daftarTersaring.isEmpty
                      ? Center(
                          child: Text(
                            _kataKunci.trim().isEmpty
                                ? 'Tidak ada pengajuan berstatus $_statusFilter.'
                                : 'Tidak ditemukan hasil untuk "$_kataKunci".',
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _daftarTersaring.length,
                          itemBuilder: (_, index) {
                            final item = _daftarTersaring[index];
                            return KartuPengajuanDispen(
                              item: item,
                              onCetakPdf: () => _prosesNomorDanCetakPdf(item),
                              onUploadPdf: () => _uploadPdfTtd(item),
                              onKirimWa: () async {
                                // 1. Buka WhatsApp dan kirim pesan
                                final errorMsg = await WaHelper.kirimDispen(
                                  item,
                                );

                                if (errorMsg != null) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(errorMsg),
                                        backgroundColor: Colors.red.shade700,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                  return;
                                }

                                // 2. Jika PDF sudah diunggah dan status belum SELESAI, ubah status ke SELESAI
                                if (item.linkPdfTtd.isNotEmpty &&
                                    item.status != 'SELESAI') {
                                  if (!context.mounted) return;
                                  LebahLoadingDialog.show(
                                    context,
                                    title: 'Memperbarui Status...',
                                    subtitle: 'Menandai pengajuan ini sebagai SELESAI',
                                  );

                                  try {
                                    // Panggil fungsi update status di DispenApiService Anda
                                    await DispenApiService.updateStatus(
                                      idPengajuan: item.idPengajuan,
                                      status: 'SELESAI',
                                    );
                                    await _fetchData(); // Muat ulang data terbaru agar badge berubah hijau (SELESAI)
                                  } catch (_) {
                                    // Tetap aman jika gagal update status
                                  } finally {
                                    if (context.mounted) {
                                      LebahLoadingDialog.hide(context);
                                    }
                                  }
                                }
                              },

                              onEdit: () => _editPengajuan(item),
                              onHapus: () => _hapusPengajuan(item),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
