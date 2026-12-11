import 'package:flutter/material.dart';
import '../models/dispen_model.dart';

class TabelPesertaTerpilih extends StatelessWidget {
  final List<SiswaModel> daftarSiswa;
  final ValueChanged<int> onHapus;

  const TabelPesertaTerpilih({
    super.key,
    required this.daftarSiswa,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    if (daftarSiswa.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFFEFF6FF)),
          columns: const [
            DataColumn(label: Text('No')),
            DataColumn(label: Text('Nama Siswa')),
            DataColumn(label: Text('NISN / NIS')),
            DataColumn(label: Text('Kelas')),
            DataColumn(label: Text('Hapus')),
          ],
          rows: List.generate(daftarSiswa.length, (i) {
            final s = daftarSiswa[i];
            return DataRow(
              cells: [
                DataCell(Text('${i + 1}')),
                DataCell(
                  Text(
                    s.nama,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(Text('${s.nisn} / ${s.nis}')),
                DataCell(Text(s.kelas)),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => onHapus(i),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
