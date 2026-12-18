import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/dispen_model.dart';

class DispenApiService {
  static const String webAppUrl =
      'https://script.google.com/macros/s/AKfycbz1i01CrVEg5c-eN5iCzD9_Aflhp39ESOZNHapC2l2iNsoGe1GcsmUAT80eTlxY-h9I/exec';

  static Future<
    ({List<SiswaModel> siswa, List<PengajuanDispenModel> pengajuan})
  >
  fetchAllData() async {
    final res = await http.get(Uri.parse(webAppUrl));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final listSiswa = (data['siswa'] as List? ?? [])
          .map((e) => SiswaModel.fromJson(e))
          .toList();
      final listPengajuan = (data['pengajuan'] as List? ?? [])
          .map((e) => PengajuanDispenModel.fromJson(e))
          .toList();
      return (siswa: listSiswa, pengajuan: listPengajuan);
    }
    throw Exception('Gagal memuat data dari server');
  }

  static Future<Map<String, dynamic>> _postJson(
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse(webAppUrl),
      headers: {'Content-Type': 'text/plain; charset=utf-8'},
      body: jsonEncode(body),
    );
    if (response.statusCode == 200 || response.statusCode == 302) {
      if (response.body.trim().startsWith('{')) {
        return jsonDecode(response.body);
      }
      return {'status': 'success', 'message': 'Permintaan berhasil diproses'};
    }
    return {'status': 'error', 'message': 'HTTP ${response.statusCode}'};
  }

  static Future<Map<String, dynamic>> kirimPengajuan({
    required String noHp,
    required String tujuanKegiatan,
    required String hariPelaksanaan,
    required String tanggalPelaksanaan,
    required String pukul,
    required String tempat,
    required List<SiswaModel> daftarSiswa,
  }) {
    return _postJson({
      'action': 'ajukan_dispen',
      'noHp': noHp,
      'tujuanKegiatan': tujuanKegiatan,
      'hariPelaksanaan': hariPelaksanaan,
      'tanggalPelaksanaan': tanggalPelaksanaan,
      'pukul': pukul,
      'tempat': tempat,
      'daftarSiswa': daftarSiswa.map((s) => s.toJson()).toList(),
    });
  }

  static Future<Map<String, dynamic>> simpanNomorSurat({
    required String idPengajuan,
    required String nomorSurat,
    required String tanggalSurat,
  }) {
    return _postJson({
      'action': 'update_nomor_surat',
      'idPengajuan': idPengajuan,
      'nomorSurat': nomorSurat,
      'tanggalSurat': tanggalSurat,
    });
  }

  static Future<Map<String, dynamic>> uploadPdfTtd({
    required String idPengajuan,
    required Uint8List pdfBytes,
    required String fileName,
  }) {
    return _postJson({
      'action': 'upload_pdf_ttd',
      'idPengajuan': idPengajuan,
      'fileName': fileName,
      'base64Data': base64Encode(pdfBytes),
    });
  }

  static Future<Map<String, dynamic>> editPengajuan({
    required String idPengajuan,
    required String noHp,
    required String tujuanKegiatan,
    required String hariPelaksanaan,
    required String tanggalPelaksanaan,
    required String pukul,
    required String tempat,
    required List<SiswaModel> daftarSiswa,
  }) {
    return _postJson({
      'action': 'edit_pengajuan',
      'idPengajuan': idPengajuan,
      'noHp': noHp,
      'tujuanKegiatan': tujuanKegiatan,
      'hariPelaksanaan': hariPelaksanaan,
      'tanggalPelaksanaan': tanggalPelaksanaan,
      'pukul': pukul,
      'tempat': tempat,
      'daftarSiswa': daftarSiswa.map((s) => s.toJson()).toList(),
    });
  }

  static Future<Map<String, dynamic>> hapusPengajuan(String idPengajuan) {
    return _postJson({'action': 'hapus_pengajuan', 'idPengajuan': idPengajuan});
  }

  static Future<Map<String, dynamic>> updateStatus({
    required String idPengajuan,
    required String status,
  }) {
    return _postJson({
      'action': 'update_status',
      'idPengajuan': idPengajuan,
      'status': status,
    });
  }
}
