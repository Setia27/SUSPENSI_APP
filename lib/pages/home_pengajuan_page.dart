import 'package:flutter/material.dart';

import '../models/dispen_model.dart';
import '../services/dispen_api_service.dart';
import 'admin_dispen_page.dart';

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

  Future<void> _loadMasterSiswa() async {
    setState(() => _isLoadingMaster = true);
    try {
      final res = await DispenApiService.fetchAllData();
      if (mounted) {
        setState(() {
          _masterSiswa = res.siswa;
          _isLoadingMaster = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingMaster = false);
    }
  }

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

  String get _gabunganHari => _hariMulai == _hariSelesai
      ? _hariMulai
      : '$_hariMulai s.d. $_hariSelesai';

  String get _gabunganTanggal {
    final s1 = _formatTanggalIndonesia(_tglMulai);
    final s2 = _formatTanggalIndonesia(_tglSelesai);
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

  void _bukaDialogLoginAdmin() {
    final passCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Login Admin Kesiswaan / TU'),
        content: TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password Admin',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (passCtrl.text.trim() == 'admin123') {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDispenPage()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password Admin salah!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Masuk'),
          ),
        ],
      ),
    );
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
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo_lebah.gif',
                width: 85,
                height: 85,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 22),
                  SizedBox(width: 6),
                  Text(
                    'Pengajuan Terkirim',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ],
          ),
          content: const Text(
            'Permohonan Surat Dispensasi Anda telah masuk ke antrean Admin. File PDF bertanda tangan akan dikirimkan ke nomor WhatsApp yang Anda cantumkan.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _siswaTerpilih.clear();
                  _tujuanCtrl.clear();
                  _tempatCtrl.clear();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
              ),
              child: const Text('Selesai'),
            ),
          ],
        ),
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
              onPressed: _bukaDialogLoginAdmin,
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

                    // 1. PENCARIAN NAMA SISWA (AUTOCOMPLETE)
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
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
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
                        // Langsung kosongkan kolom pencarian setelah dipilih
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
                                    : 'Ketik minimal 2 huruf nama siswa (misal: Rahmi, Adilla)...',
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

                    const SizedBox(height: 12),
                    // TABEL PESERTA TERPILIH
                    if (_siswaTerpilih.isNotEmpty)
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              const Color(0xFFEFF6FF),
                            ),
                            columns: const [
                              DataColumn(label: Text('No')),
                              DataColumn(label: Text('Nama Siswa')),
                              DataColumn(label: Text('NISN / NIS')),
                              DataColumn(label: Text('Kelas')),
                              DataColumn(label: Text('Hapus')),
                            ],
                            rows: List.generate(_siswaTerpilih.length, (i) {
                              final s = _siswaTerpilih[i];
                              return DataRow(
                                cells: [
                                  DataCell(Text('${i + 1}')),
                                  DataCell(
                                    Text(
                                      s.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  DataCell(Text('${s.nisn} / ${s.nis}')),
                                  DataCell(Text(s.kelas)),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => setState(
                                        () => _siswaTerpilih.removeAt(i),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    // 2. DETAIL KEGIATAN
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
                    // PILIH RENTANG TANGGAL & HARI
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
                    // TOMBOL KIRIM PENGAJUAN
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
