import 'package:flutter/material.dart';
import '../models/dispen_model.dart';

class FilterStatusDispen extends StatelessWidget {
  static const List<String> opsiStatus = [
    'SEMUA',
    'MENUNGGU',
    'DIPROSES',
    'SELESAI',
  ];

  final List<PengajuanDispenModel> semuaPengajuan;
  final String statusAktif;
  final ValueChanged<String> onPilih;
  final TextEditingController searchController;
  final String kataKunci;
  final ValueChanged<String> onCariBerubah;

  const FilterStatusDispen({
    super.key,
    required this.semuaPengajuan,
    required this.statusAktif,
    required this.onPilih,
    required this.searchController,
    required this.kataKunci,
    required this.onCariBerubah,
  });

  int _hitung(String status) {
    if (status == 'SEMUA') return semuaPengajuan.length;
    return semuaPengajuan
        .where((p) => p.status.trim().toUpperCase() == status)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onCariBerubah,
            decoration: InputDecoration(
              hintText: 'Cari nama siswa, kelas, kegiatan, no. surat, atau WA...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: kataKunci.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        searchController.clear();
                        onCariBerubah('');
                      },
                    ),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: opsiStatus.map((status) {
                final terpilih = statusAktif == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$status (${_hitung(status)})'),
                    selected: terpilih,
                    selectedColor: const Color(0xFF1E3A8A),
                    labelStyle: TextStyle(
                      color: terpilih ? Colors.white : const Color(0xFF1E293B),
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => onPilih(status),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
