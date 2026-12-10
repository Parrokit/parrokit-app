// 주소로 받은 내용의 앞 200바이트로 웹 페이지인지 볼 때(정리 잡 반복 789,
// 참·거짓 뒤집기). 200바이트가 한글 한 글자(3바이트)의 가운데를 자를 수 있어
// 깨진 글자를 허용하고 푼다(`allowMalformed: true`). 허용하지 않으면 **올바른
// 한국어 CSV가 '읽을 수 없는 내용'으로 넘어진다.**
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_transfer.dart';

void main() {
  test('앞 200바이트가 한글 가운데를 잘라도 CSV로 읽는다', () {
    const header = 'text,meaning\n';
    // '안'의 첫 바이트가 199번째(0부터)에 오게 맞춘다.
    final text = 'a' * (199 - header.length - 1);
    final csv = '$header$text,안녕\n';
    final bytes = Uint8List.fromList(utf8.encode(csv));
    expect(utf8.encode('$header$text,').length, 199);

    final rows = SentenceTransfer.parseDownloaded(bytes);
    expect(rows.single.text, text);
    expect(rows.single.translation, '안녕');
  });
}
