import 'package:flutter/material.dart';

class DatePickerHelper {
  static Future<DateTimeRange?> pilihRentangTanggal(
    BuildContext context, {
    required DateTimeRange initialRange,
  }) {
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      initialDateRange: initialRange,
      helpText: 'PILIH TANGGAL KEGIATAN',
      cancelText: 'BATAL',
      confirmText: 'PILIH TANGGAL',
      saveText: 'PILIH TANGGAL',
      builder: (context, child) {
        final screenHeight = MediaQuery.of(context).size.height;

        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color.fromARGB(254, 76, 162, 243),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            datePickerTheme: const DatePickerThemeData(
              rangeSelectionBackgroundColor: Color.fromARGB(254, 219, 234, 254),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                backgroundColor: const Color.fromARGB(254, 76, 162, 243),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 400,
                  // Tinggi otomatis menyesuaikan 88% tinggi layar (maksimal 520px)
                  maxHeight: (screenHeight * 0.88).clamp(380.0, 520.0),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: child!,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
