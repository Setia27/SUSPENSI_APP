class PdfDispenFormatter {
  static String bulanRomawi(int month) {
    const romawi = [
      '', 'I', 'II', 'III', 'IV', 'V', 'VI',
      'VII', 'VIII', 'IX', 'X', 'XI', 'XII',
    ];
    return romawi[month];
  }

  static String formatNomorLengkap(String nomorUrut, DateTime tgl) {
    final urut = nomorUrut.trim().isEmpty ? '....' : nomorUrut.trim();
    return '422/$urut/SMAN1LBG-CADISDIKWIL.VI/${bulanRomawi(tgl.month)}/${tgl.year}';
  }

  static String bersihkanFormatTanggal(String raw) {
    if (!raw.contains('GMT')) return raw;
    try {
      final parts = raw.split(' ');
      const mapBulan = {
        'Jan': 'Januari', 'Feb': 'Februari', 'Mar': 'Maret', 'Apr': 'April',
        'May': 'Mei', 'Jun': 'Juni', 'Jul': 'Juli', 'Aug': 'Agustus',
        'Sep': 'September', 'Oct': 'Oktober', 'Nov': 'November', 'Dec': 'Desember',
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
}
