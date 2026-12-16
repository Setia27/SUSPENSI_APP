import 'package:flutter/material.dart';

import '../models/dispen_model.dart';
import '../services/dispen_api_service.dart';
import '../widgets/dialog_login_admin.dart';
import '../widgets/dialog_nomor_cetak.dart';
import '../widgets/dialog_pengajuan_terkirim.dart';
import '../widgets/tabel_peserta_terpilih.dart';
import '../widgets/lebah_loading_dialog.dart';

class HomePengajuanPage extends StatefulWidget {
  const HomePengajuanPage({super.key});

  @override
  State<HomePengajuanPage> createState() => _HomePengajuanPageState();
}

class _HomePengajuanPageState extends State<HomePengajuanPage> {
  List<SiswaModel> _masterSiswa = [];
  final List<SiswaModel> _siswaTerpilih = [];
  bool _isLoadingMaster = true;
  bool _isSubmitting = false;

  TextEditingController? _searchSiswaCtrl;
  final _tujuanCtrl = TextEditingController();
  final _pukulCtrl = TextEditingController(text: '08.00 WIB s.d. Selesai');
  final _tempatCtrl = TextEditingController();
  final _noHpCtrl = TextEditingController();

  final List<String> _daftarHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  String _hariMulai = 'Rabu';
  String _hariSelesai = 'Rabu';

  DateTime _tglMulai = DateTime.now().add(const Duration(days: 1));
  DateTime _tglSelesai = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _loadMasterSiswa();
  }

  @override
  void dispose() {
    _tujuanCtrl.dispose();
    _pukulCtrl.dispose();
    _tempatCtrl.dispose();
    _noHpCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMasterSiswa() async {
    setState(() => _isLoadingMaster = true);

    bool dialogTerbuka = false;

    // Tampilkan dialog setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isLoadingMaster) {
        dialogTerbuka = true;
        LebahLoadingDialog.show(
          context,
          title: 'Memuat Data Siswa...',
          subtitle: 'Menyiapkan daftar nama siswa dari server',
        );
      }
    });

    try {
      final res = await DispenApiService.fetchAllData();
      if (mounted) {
        setState(() {
          _masterSiswa = res.siswa;
        });
      }
    } catch (_) {
      // Opsional: Anda bisa menambahkan pesan error SnackBar di sini jika gagal
    } finally {
      if (mounted) {
        setState(() => _isLoadingMaster = false);
        if (dialogTerbuka) {
          LebahLoadingDialog.hide(context);
        }
      }
    }
  }

  String get _gabunganHari => _hariMulai == _hariSelesai
      ? _hariMulai
      : '$_hariMulai s.d. $_hariSelesai';

  String get _gabunganTanggal {
    final s1 = DialogNomorCetak.formatTanggalIndonesia(_tglMulai);
    final s2 = DialogNomorCetak.formatTanggalIndonesia(_tglSelesai);
    return s1 == s2 ? s1 : '$s1 s.d. $s2';
  }

  void _tambahSiswaKeList(SiswaModel siswa) {
    if (_siswaTerpilih.length >= 30) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 30 siswa per pengajuan surat dispensasi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_siswaTerpilih.any(
      (s) => s.nisn == siswa.nisn && s.nama == siswa.nama,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${siswa.nama} sudah ada di dalam daftar!')),
      );
      return;
    }
    setState(() => _siswaTerpilih.add(siswa));
  }

  Future<void> _pilihRentangTanggal() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _tglMulai, end: _tglSelesai),
    );
    if (picked != null) {
      setState(() {
        _tglMulai = picked.start;
        _tglSelesai = picked.end;
        _hariMulai = _daftarHari[picked.start.weekday - 1];
        _hariSelesai = _daftarHari[picked.end.weekday - 1];
      });
    }
  }

  Future<void> _kirimPengajuan() async {
    if (_siswaTerpilih.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 nama siswa terlebih dahulu!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_tujuanCtrl.text.trim().isEmpty ||
        _tempatCtrl.text.trim().isEmpty ||
        _noHpCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi tujuan kegiatan, tempat, dan nomor WhatsApp pemohon!',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await DispenApiService.kirimPengajuan(
      noHp: _noHpCtrl.text.trim(),
      tujuanKegiatan: _tujuanCtrl.text.trim(),
      hariPelaksanaan: _gabunganHari,
      tanggalPelaksanaan: _gabunganTanggal,
      pukul: _pukulCtrl.text.trim(),
      tempat: _tempatCtrl.text.trim(),
      daftarSiswa: _siswaTerpilih,
    );
    setState(() => _isSubmitting = false);

    if (!mounted) return;
    if (res['status'] == 'success') {
      DialogPengajuanTerkirim.show(
        context,
        onSelesai: () {
          setState(() {
            _siswaTerpilih.clear();
            _tujuanCtrl.clear();
            _tempatCtrl.clear();
          });
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Gagal mengirim pengajuan'),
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
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                'assets/images/logo_sekolah.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.school,
                  color: Color(0xFF1E3A8A),
                  size: 28,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SUSPENSI - Surat Khusus Dispensasi Siswa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'SMA Negeri 1 Lembang',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => DialogLoginAdmin.show(context),
              icon: const Icon(Icons.admin_panel_settings, size: 18),
              label: const Text('Login Admin'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E3A8A),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Formulir Pengajuan Surat Dispensasi',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Cari dan pilih nama peserta (maksimal 30 siswa), lalu lengkapi detail kegiatan di bawah ini.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '1. Cari Nama Siswa (${_siswaTerpilih.length}/30 dipilih)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        if (_isLoadingMaster)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/images/logo_lebah.gif',
                                width: 26,
                                height: 26,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Memuat siswa...',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Autocomplete<SiswaModel>(
                      displayStringForOption: (s) =>
                          '${s.nama} (${s.kelas} - ${s.nisn})',
                      optionsBuilder: (TextEditingValue textValue) {
                        final q = textValue.text.trim().toLowerCase();
                        if (q.isEmpty) return Iterable<SiswaModel>.empty();
                        return _masterSiswa.where(
                          (s) =>
                              s.nama.toLowerCase().contains(q) ||
                              s.nisn.contains(q) ||
                              s.kelas.toLowerCase().contains(q),
                        );
                      },
                      onSelected: (SiswaModel pilihan) {
                        _tambahSiswaKeList(pilihan);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _searchSiswaCtrl?.clear();
                        });
                      },
                      fieldViewBuilder:
                          (ctx, controller, focusNode, onSubmitted) {
                            _searchSiswaCtrl = controller;
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                hintText: _masterSiswa.isEmpty
                                    ? 'Data siswa di tab dataSiswa belum diisi...'
                                    : 'Ketik minimal 2 huruf nama siswa (misal: Rahmi, Putri)...',
                                prefixIcon: const Icon(Icons.person_search),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => controller.clear(),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                    ),
                    if (_siswaTerpilih.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      TabelPesertaTerpilih(
                        daftarSiswa: _siswaTerpilih,
                        onHapus: (i) =>
                            setState(() => _siswaTerpilih.removeAt(i)),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const Text(
                      '2. Rincian Kegiatan & Kontak Pemohon',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _tujuanCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tujuan Mengikuti Kegiatan',
                        hintText: 'Contoh: Latihan Persiapan O2SN, Cabor Panjat Tebing',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.emoji_events_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pilihRentangTanggal,
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        'Pilih Rentang Tanggal Pelaksanaan: $_gabunganTanggal',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField(
                            initialValue: _hariMulai,
                            decoration: const InputDecoration(
                              labelText: 'Hari Mulai',
                              border: OutlineInputBorder(),
                            ),
                            items: _daftarHari
                                .map(
                                  (h) => DropdownMenuItem(
                                    value: h,
                                    child: Text(h),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _hariMulai = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField(
                            initialValue: _hariSelesai,
                            decoration: const InputDecoration(
                              labelText: 'Hari Selesai',
                              border: OutlineInputBorder(),
                            ),
                            items: _daftarHari
                                .map(
                                  (h) => DropdownMenuItem(
                                    value: h,
                                    child: Text(h),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _hariSelesai = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _pukulCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Pukul',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.access_time),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _noHpCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'No. WhatsApp Pemohon',
                              hintText: 'Contoh: 081234567890',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.phone_android),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _tempatCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Tempat Pelaksanaan',
                        hintText: 'Contoh: SMA Negeri 1 Lembang, Jl. Maribaya No. 68 Lembang',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _kirimPengajuan,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                        label: Text(
                          _isSubmitting
                              ? 'Mengirim Pengajuan...'
                              : 'Kirim Pengajuan Surat Dispensasi',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
