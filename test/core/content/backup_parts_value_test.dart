// 백업에 담을 것(BackupParts)이 값으로 같으면 같게 다뤄지는지(정리 잡 반복 525).
//
// 고르기·manifest 읽기·겹치기는 `study_data_transfer_test`가 본다. 남은 것은
// 값 클래스의 짝: 같은 값이면 해시도 같다(집합·맵 열쇠로 쓸 때 하나로 모인다).
// 로그에 남는 글은 담은 것의 이름을 차례대로 적는다 - 무엇을 백업했는지
// 로그만 보고 알 수 있게.
//
// 실행: flutter test test/core/content/backup_parts_value_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/study_data_transfer.dart';

void main() {
  final all = [
    for (final c in [true, false])
      for (final s in [true, false])
        for (final w in [true, false])
          BackupParts(clips: c, sentences: s, words: w),
  ];

  test('같은 값이면 같고 해시도 같다(여덟 가지 모두)', () {
    for (final p in all) {
      final copy = BackupParts.fromManifest(p.names);
      expect(copy, p, reason: '$p');
      expect(copy.hashCode, p.hashCode, reason: '$p');
    }
  });

  test('다른 값은 다르고, 집합에 넣으면 여덟으로 모인다', () {
    final set = {...all, ...all.map((p) => p.copyWith())};
    expect(set, hasLength(8));
    expect(const BackupParts.all() == const BackupParts(words: false), isFalse);
  });

  test('로그 글은 담은 것의 이름을 차례대로 적는다', () {
    expect('${const BackupParts.all()}', 'BackupParts(clips,sentences,words)');
    expect(
        '${const BackupParts(clips: false)}', 'BackupParts(sentences,words)');
    expect('${const BackupParts(clips: false, sentences: false, words: false)}',
        'BackupParts()');
  });
}
