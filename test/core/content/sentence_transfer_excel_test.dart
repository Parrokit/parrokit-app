// 엑셀에서 저장한 xlsx 읽기(정리 잡 반복 549).
//
// 앱이 내보낸 xlsx(글을 칸 안에 바로 적는 inlineStr)는
// `sentence_transfer_test`가 본다. 진짜 엑셀은 다르게 적는다:
// - 글을 `sharedStrings.xml`에 한 번씩 모아 두고 칸에는 번호만 적는다(t="s")
// - 빈 칸은 아예 적지 않는다(A1 다음이 C1일 수 있다). 칸 자리(r="C1")로
//   맞춰 넣어야 발음이 뜻 자리로 밀리지 않는다
// - 숫자는 종류 없이 값만 적는다
// - 시트가 없으면 읽을 수 없다고 한다
//
// 실행: flutter test test/core/content/sentence_transfer_excel_test.dart
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_transfer.dart';

/// 엑셀처럼 공유 글 표를 쓰는 xlsx. [rows]의 칸은 (자리, 글 번호 또는 숫자 값).
Uint8List _excel(
    List<String> shared, List<List<(String, String, String?)>> rows,
    {bool withSheet = true}) {
  final sst = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?><sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');
  for (final s in shared) {
    sst.write('<si><t>$s</t></si>');
  }
  sst.write('</sst>');
  final sheet = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>');
  for (var r = 0; r < rows.length; r++) {
    sheet.write('<row r="${r + 1}">');
    for (final (ref, value, type) in rows[r]) {
      final t = type == null ? '' : ' t="$type"';
      sheet.write('<c r="$ref${r + 1}"$t><v>$value</v></c>');
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData></worksheet>');
  final archive = Archive()
    ..add(ArchiveFile.string('xl/sharedStrings.xml', sst.toString()));
  if (withSheet) {
    archive
        .add(ArchiveFile.string('xl/worksheets/sheet1.xml', sheet.toString()));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  test('공유 글 표의 번호로 글을 찾아 읽는다', () {
    final bytes = _excel(
      ['문장', '뜻', '발음', 'Hello', '안녕', '헬로'],
      [
        [('A', '0', 's'), ('B', '1', 's'), ('C', '2', 's')],
        [('A', '3', 's'), ('B', '4', 's'), ('C', '5', 's')],
      ],
    );
    final got = SentenceTransfer.parse(bytes, 'from-excel.xlsx').single;
    expect(got.text, 'Hello');
    expect(got.translation, '안녕');
    expect(got.pronunciation, '헬로');
  });

  test('빈 칸을 건너뛴 줄도 칸 자리대로 맞춘다(발음이 뜻 자리로 안 밀린다)', () {
    final bytes = _excel(
      ['문장', '뜻', '발음', 'Hello', '헬로'],
      [
        [('A', '0', 's'), ('B', '1', 's'), ('C', '2', 's')],
        [('A', '3', 's'), ('C', '4', 's')], // B(뜻)가 비었다
      ],
    );
    final got = SentenceTransfer.parse(bytes, 'gap.xlsx').single;
    expect(got.text, 'Hello');
    expect(got.translation, '');
    expect(got.pronunciation, '헬로');
  });

  // 칸이 자리 순서대로 오지 않아도(뒤 칸이 먼저) 제 자리에 넣는다. 앞에서
  // 빈 칸으로 채워 둔 자리를 나중 칸이 덮어야 한다(반복 556).
  test('칸이 뒤섞여 와도 제 자리에 넣는다', () {
    final bytes = _excel(
      ['문장', '뜻', '발음', 'Hello', '안녕', '헬로'],
      [
        [('A', '0', 's'), ('B', '1', 's'), ('C', '2', 's')],
        [('C', '5', 's'), ('A', '3', 's'), ('B', '4', 's')],
      ],
    );
    final got = SentenceTransfer.parse(bytes, 'shuffled.xlsx').single;
    expect(got.text, 'Hello');
    expect(got.translation, '안녕');
    expect(got.pronunciation, '헬로');
  });

  test('숫자 칸은 값 그대로 글로 읽는다', () {
    final bytes = _excel(
      ['문장', '뜻'],
      [
        [('A', '0', 's'), ('B', '1', 's')],
        [('A', '2024', null), ('B', '1', 's')],
      ],
    );
    final got = SentenceTransfer.parse(bytes, 'num.xlsx').single;
    expect(got.text, '2024');
    expect(got.translation, '뜻');
  });

  test('시트가 없으면 읽을 수 없다고 한다', () {
    final bytes = _excel(['문장'], const [], withSheet: false);
    expect(
        () => SentenceTransfer.parse(bytes, 'empty.xlsx'),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', '시트를 찾지 못했어요.')));
  });
}
