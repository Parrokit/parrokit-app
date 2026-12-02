// 익힌 기록을 서버에도 둔다(사용자 요청 2026-12-02).
//
// 전에는 기기에만 있어서 앱을 지우거나 폰을 바꾸면 레벨과 기록이 처음부터였다.
import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/progress_cloud_sync.dart';
import 'package:parrokit/core/content/progress_transfer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const uid = 'u1';
  const xpKey = 'parrokit.parrot.xp.v2.$uid';
  const historyKey = 'parrokit.practice.history.v1.$uid';
  const reviewsKey = 'parrokit.word_reviews.v1.$uid';
  const logKey = 'parrokit.practice_log.v1.$uid';
  const goalKey = 'parrokit.practice.daily_goal.v1.$uid';

  late FakeFirebaseFirestore firestore;

  ProgressCloudSync sync() => ProgressCloudSync(
        firestore: firestore,
        prefs: SharedPreferences.getInstance,
      );

  setUp(() {
    firestore = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
  });

  group('합치기', () {
    test('한쪽에만 있으면 그대로', () {
      expect(mergeProgressValue(xpKey, null, 30), 30);
      expect(mergeProgressValue(xpKey, 30, null), 30);
    });

    test('쌓이는 수(XP)는 큰 쪽', () {
      expect(mergeProgressValue(xpKey, 30, 52), 52);
      expect(mergeProgressValue(xpKey, 60, 52), 60);
    });

    test('설정 같은 수(하루 목표)는 이 기기 것', () {
      // 목표는 줄일 수도 있다 - 큰 쪽을 고르면 줄인 목표가 되돌아간다.
      expect(mergeProgressValue(goalKey, 3, 10), 3);
    });

    test('날짜별 수는 날짜마다 큰 쪽, 한쪽에만 있는 날도 남는다', () {
      final merged = mergeProgressValue(
        historyKey,
        jsonEncode({'2026-12-01': 3, '2026-12-02': 1}),
        jsonEncode({'2026-12-01': 5, '2026-11-30': 2}),
      )! as String;
      expect(jsonDecode(merged),
          {'2026-12-01': 5, '2026-12-02': 1, '2026-11-30': 2});
    });

    test('단어 복습은 단어마다 더 최근에 한 쪽', () {
      final merged = mergeProgressValue(
        reviewsKey,
        jsonEncode({
          'w1': {'step': 1, 'lastReviewedAt': 100},
          'w2': {'step': 3, 'lastReviewedAt': 500},
        }),
        jsonEncode({
          'w1': {'step': 2, 'lastReviewedAt': 200},
          'w2': {'step': 1, 'lastReviewedAt': 300},
          'w3': {'step': 1, 'lastReviewedAt': 50},
        }),
      )! as String;
      final words = jsonDecode(merged) as Map;
      expect(words['w1']['step'], 2, reason: '서버 쪽이 더 최근');
      expect(words['w2']['step'], 3, reason: '이 기기 쪽이 더 최근');
      expect(words.containsKey('w3'), isTrue, reason: '서버에만 있던 단어');
    });

    test('연습 로그는 이 기기 것에 서버에만 있는 것을 덧붙인다', () {
      final merged = mergeProgressValue(
        logKey,
        jsonEncode([
          {'id': 'a'},
          {'id': 'b'},
        ]),
        jsonEncode([
          {'id': 'b'},
          {'id': 'c'},
        ]),
      )! as String;
      expect(jsonDecode(merged), [
        {'id': 'a'},
        {'id': 'b'},
        {'id': 'c'},
      ]);
    });
  });

  group('올리기·받기', () {
    test('로그인한 계정의 기록만 올리고, 바뀐 것만 다시 올린다', () async {
      SharedPreferences.setMockInitialValues({
        xpKey: 40,
        historyKey: jsonEncode({'2026-12-02': 2}),
        // 다른 계정·손님 기록은 올리지 않는다.
        'parrokit.parrot.xp.v2.guest': 999,
        'parrokit.parrot.xp.v2.u2': 777,
      });
      final s = sync();

      expect(await s.push(uid), 2);
      final docs = await firestore
          .collection('users')
          .doc(uid)
          .collection(ProgressCloudSync.collection)
          .get();
      expect(docs.docs.map((d) => d.id).toSet(),
          {'parrot.xp.v2', 'practice.history.v1'});
      expect(decodeProgressValue(docs.docs
          .firstWhere((d) => d.id == 'parrot.xp.v2')
          .data()[ProgressCloudSync.valueField]), 40);

      // 아무것도 안 바뀌면 쓰지 않는다.
      expect(await s.push(uid), 0);

      // 하나만 바뀌면 그 하나만.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(xpKey, 45);
      expect(await s.push(uid), 1);
    });

    test('앱을 다시 깐 기기(빈 기기)에서 받으면 기록이 돌아온다', () async {
      // 첫 기기가 올린다.
      SharedPreferences.setMockInitialValues({
        xpKey: 120,
        reviewsKey: jsonEncode({
          'w1': {'step': 4, 'lastReviewedAt': 900},
        }),
      });
      await sync().push(uid);

      // 앱을 지우고 다시 깐다.
      SharedPreferences.setMockInitialValues({});
      final written = await sync().pull(uid);

      final prefs = await SharedPreferences.getInstance();
      expect(written, 2);
      expect(prefs.getInt(xpKey), 120);
      expect((jsonDecode(prefs.getString(reviewsKey)!) as Map)['w1']['step'], 4);
    });

    test('받을 때 이 기기 것과 합친다', () async {
      SharedPreferences.setMockInitialValues({xpKey: 80});
      await sync().push(uid);

      // 다른 기기: XP가 더 낮고 오늘 기록이 있다.
      SharedPreferences.setMockInitialValues({
        xpKey: 30,
        historyKey: jsonEncode({'2026-12-02': 1}),
      });
      await sync().pull(uid);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(xpKey), 80, reason: 'XP는 큰 쪽');
      expect(prefs.getString(historyKey), isNotNull, reason: '이 기기 기록은 남는다');
    });

    test('로그인 안 한 사람은 올리지도 받지도 않는다', () async {
      SharedPreferences.setMockInitialValues({'parrokit.parrot.xp.v2.guest': 10});
      final s = sync();
      expect(await s.push('guest'), 0);
      expect(await s.pull('guest'), 0);
      expect(await s.push(''), 0);
    });
  });

  group('짝이 맞다', () {
    test('담는 키가 백업과 같다', () {
      expect(ProgressCloudSync.keysFor(uid),
          [for (final p in progressKeyPrefixes) '$p$uid']);
    });

    test('규칙이 주인에게만 그 자리를 열고 두 칸만 받는다', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('match /${ProgressCloudSync.collection}/{docId}'));
      final at = rules.indexOf('match /${ProgressCloudSync.collection}/{docId}');
      expect(at, greaterThan(-1));
      // `{docId}`의 괄호에서 끊기지 않게 덩어리를 닫는 줄로 자른다.
      final block = rules.substring(at, rules.indexOf('\n      }', at));
      expect(block, contains('isOwner(userId)'));
      expect(
          block,
          contains("hasOnly(['${ProgressCloudSync.valueField}', "
              "'${ProgressCloudSync.updatedAtField}'])"));
    });

    test('규칙이 받는 문서 id 길이 안에 모든 기록 이름이 든다', () {
      for (final prefix in progressKeyPrefixes) {
        expect(ProgressCloudSync.docIdFor(prefix).length, lessThanOrEqualTo(64),
            reason: prefix);
      }
    });

    test('앱이 로그인할 때 붙인다', () {
      final app = File('lib/core/app/app.dart')
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      expect(app, contains('ProgressCloudSync.instance.attach(uid)'));
    });

    test('탈퇴하면 서버가 users 아래를 통째로 지운다', () {
      // 진도 문서가 탈퇴 뒤에 남지 않는 까닭. 이것이 바뀌면 진도도 따로 지워야 한다.
      final server = File('functions/src/accountDelete.ts').readAsStringSync();
      expect(server, contains('recursiveDelete'));
    });
  });
}
