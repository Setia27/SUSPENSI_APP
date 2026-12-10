import 'dart:convert';

class SiswaModel {
  final String nama;
  final String nisn;
  final String nis;
  final String kelas;

  SiswaModel({
    required this.nama,
    required this.nisn,
    required this.nis,
    required this.kelas,
  });

  factory SiswaModel.fromJson(Map<String, dynamic> json) {
    return SiswaModel(
      nama: json['nama']?.toString() ?? '',
      nisn: json['nisn']?.toString() ?? '',
      nis: json['nis']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'nisn': nisn,
        'nis': nis,
        'kelas': kelas,
      };
}

class PengajuanDispenModel {
  final String idPengajuan;
  final String tanggalAju;
  final String noHp;
  final String tujuanKegiatan;
  final String hariPelaksanaan;
  final String tanggalPelaksanaan;
  final String pukul;
  final String tempat;
  final List<SiswaModel> daftarSiswa;
  final String status;
  final String nomorSurat;
  final String tanggalSurat;
  final String linkPdfTtd;

  PengajuanDispenModel({
    required this.idPengajuan,
    required this.tanggalAju,
    required this.noHp,
    required this.tujuanKegiatan,
    required this.hariPelaksanaan,
    required this.tanggalPelaksanaan,
    required this.pukul,
    required this.tempat,
    required this.daftarSiswa,
    required this.status,
    required this.nomorSurat,
    required this.tanggalSurat,
    required this.linkPdfTtd,
  });

  factory PengajuanDispenModel.fromJson(Map<String, dynamic> json) {
    List<SiswaModel> parsedSiswa = [];
    try {
      final raw = json['daftarSiswaJson']?.toString() ?? '[]';
      final decoded = jsonDecode(raw) as List;
      parsedSiswa = decoded.map((e) => SiswaModel.fromJson(e)).toList();
    } catch (_) {}

    return PengajuanDispenModel(
      idPengajuan: json['idPengajuan']?.toString() ?? '',
      tanggalAju: json['tanggalAju']?.toString() ?? '',
      noHp: json['noHp']?.toString() ?? '',
      tujuanKegiatan: json['tujuanKegiatan']?.toString() ?? '',
      hariPelaksanaan: json['hariPelaksanaan']?.toString() ?? '',
      tanggalPelaksanaan: json['tanggalPelaksanaan']?.toString() ?? '',
      pukul: json['pukul']?.toString() ?? '',
      tempat: json['tempat']?.toString() ?? '',
      daftarSiswa: parsedSiswa,
      status: json['status']?.toString() ?? 'MENUNGGU',
      nomorSurat: json['nomorSurat']?.toString() ?? '',
      tanggalSurat: json['tanggalSurat']?.toString() ?? '',
      linkPdfTtd: json['linkPdfTtd']?.toString() ?? '',
    );
  }
}
