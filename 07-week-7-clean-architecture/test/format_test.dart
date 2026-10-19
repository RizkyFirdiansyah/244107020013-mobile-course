import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/format.dart';

void main() {
  test('formatDateTime memformat tanggal & waktu lokal dengan benar', () {
    final result = formatDateTime(DateTime(2026, 10, 9, 18, 26));
    expect(result, '09 Okt 2026, 18:26');
  });

  test('parseNoteId aman terhadap input tidak valid', () {
    expect(parseNoteId('12'), 12);
    expect(parseNoteId('abc'), isNull);
    expect(parseNoteId(null), isNull);
  });
}
