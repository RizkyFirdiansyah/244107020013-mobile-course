/// Fungsi murni untuk format & parsing, terpisah dari widget.
///
/// Berada di `lib/core` yang sengaja dijaga bebas Flutter sehingga bisa diuji
/// tanpa widget, sesuai dependency rule.
library;

/// Nama-nama bulan singkat dalam Bahasa Indonesia.
const _bulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _duaDigit(int value) => value.toString().padLeft(2, '0');

/// Mengubah waktu (dikonversi dulu ke zona lokal) menjadi format ramah baca,
/// misalnya `09 Okt 2026, 18:26`.
String formatDateTime(DateTime value) {
  final local = value.toLocal();
  return '${_duaDigit(local.day)} ${_bulanSingkat[local.month - 1]} '
      '${local.year}, ${_duaDigit(local.hour)}:${_duaDigit(local.minute)}';
}

/// Parsing rute parameter id catatan menjadi `int?` yang aman
/// (gagal parse akan menghasilkan `null`, bukan exception).
int? parseNoteId(String? raw) => int.tryParse(raw ?? '');
