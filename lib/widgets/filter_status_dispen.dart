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

  const FilterStatusDispen({
    super.key,
    required this.semuaPengajuan,
    required this.statusAktif,
    required this.onPilih,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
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
    );
  }
}
