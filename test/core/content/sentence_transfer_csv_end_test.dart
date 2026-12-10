// CSV가 따옴표로 닫힌 칸에서 줄바꿈 없이 끝날 때(정리 잡 반복 756, 경계
// 변이 훑기). 엑셀·구글 시트에서 내보낸 파일은 마지막 줄 끝에 줄바꿈이
// 없는 경우가 흔하다. 닫는 따옴표 다음 글자를 볼 때 파일 끝을 넘겨 읽으면
// 가져오기 전체가 넘어진다.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_transfer.dart';

void main() {
  test('마지막 칸이 따옴표로 끝나도 줄바꿈 없이 읽는다', () {
    const csv = '문장,뜻\n"Hello, you","안녕, 너"';
    final rows = SentenceTransfer.parse(
        Uint8List.fromList(utf8.encode(csv)), 'list.csv');

    expect(rows, hasLength(1));
    expect(rows.single.text, 'Hello, you');
    expect(rows.single.translation, '안녕, 너');
  });

  test('파일 끝 바로 앞의 겹따옴표는 따옴표 한 글자로 읽는다', () {
    const csv = '문장,뜻\n"Say ""hi""","인사"';
    final rows = SentenceTransfer.parse(
        Uint8List.fromList(utf8.encode(csv)), 'list.csv');

    expect(rows.single.text, 'Say "hi"');
    expect(rows.single.translation, '인사');
  });
}
