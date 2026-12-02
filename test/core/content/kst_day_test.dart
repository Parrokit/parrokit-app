// 한국 자정 기준 '하루' 열쇠를 한 곳에서(정리 잡 반복 323).
//
// XP 하루치·문장 활동 하루치·공유 한도 문서 id가 같은 두 줄을 따로 적었다.
// 공유 한도 id는 firestore.rules의 shareDayKey()와 글자까지 같아야 한다.
//
// 실행: flutter test test/core/content/kst_day_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/kst_day.dart';
import 'package:parrokit/core/content/parrot_xp_day.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';

void main() {
  test('한국 자정에 날이 바뀐다(UTC 15시)', () {
    expect(kstDayKey(DateTime.utc(2026, 12, 31, 14, 59)), '2026-12-31');
    expect(kstDayKey(DateTime.utc(2026, 12, 31, 15, 0)), '2027-1-1');
  });

  test('앞에 0을 붙이지 않는다(규칙·서버와 같은 꼴)', () {
    expect(kstDayKey(DateTime.utc(2026, 1, 5, 3)), '2026-1-5');
  });

  test('기기 시간대와 상관없이 UTC로 바꿔 센다', () {
    final at = DateTime.utc(2026, 6, 1, 16);
    expect(kstDayKey(at.toLocal()), kstDayKey(at));
  });

  test('XP·문장 활동 하루치가 같은 열쇠를 쓴다', () {
    for (final at in [
      DateTime.utc(2026, 12, 31, 14, 59),
      DateTime.utc(2026, 12, 31, 15),
      DateTime.utc(2026, 1, 5, 3),
    ]) {
      expect(parrotXpDay(at), kstDayKey(at));
      expect(sentenceDayKey(at), kstDayKey(at));
    }
  });

  test('공유 한도 문서 id는 규칙의 shareDayKey와 같은 꼴로 만든다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains("request.time + duration.value(9, 'h')"));
    expect(
        rules,
        contains(
            "string(t.year()) + '-' + string(t.month()) + '-' + string(t.day())"));
    final repo = File('lib/core/content/shared_sentence_repository.dart')
        .readAsStringSync();
    expect(repo, contains(".collection('share_quota')"));
    expect(repo, contains('.doc(kstDayKey(now))'));
  });

  test('9시간을 따로 더하는 곳은 이 파일과 사용자 파일 하나뿐이다', () {
    final owners = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (file.readAsStringSync().contains('Duration(hours: 9)')) {
        owners.add(file.path);
      }
    }
    expect(owners..sort(), [
      // 사용자의 커밋 안 된 작업이 있는 파일이라 이 루프가 건드리지 않는다.
      'lib/core/content/cloud_sentence_assist.dart',
      'lib/core/content/kst_day.dart',
    ]);
  });
}
