// 문장 상세에서 따라 말하기를 마친 뒤의 알림(정리 잡 반복 824, `==`·`!=` 바꾸기).
//
// 알림은 '점수 · (단계가 오르면) 문장 단계가 올랐어요 · (오늘 몫을 다 채우면)
// 그렇다고 · (XP가 있으면) +XP · 기록했어요'로 붙는다. 이 알림을 보는 테스트가
// 없어서 `total != null && result.leveledTo != null`의 어느 쪽을 뒤집어도
// 통과했다 - 그러면 단계가 오르지 않아도 '올랐어요'가 붙거나, 올라도 안 붙는다.
//
// 실행: flutter test test/features/collection/sentence_practice_notice_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';
import 'package:parrokit/core/speech/presentation/speech_practice_view.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_collection_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('첫 연습은 단계가 올랐다고, 다음은 안 붙이고, 오늘 몫을 채우면 그렇다고 알린다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    MySentenceStore.cloud = null;
    final repo =
        FirestoreSharedSentenceRepository(firestore: FakeFirebaseFirestore());
    await MySentenceStore.add('guest', language: '영어', text: 'Hello there!');
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SentenceCollectionPreview(repository: repo))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('내 문장'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hello there!'));
    await tester.pumpAndSettle();

    Future<String> practice() async {
      tester
          .widget<SpeechPracticeView>(
              find.byKey(const ValueKey('sentence-speech-practice')))
          .onComplete(1.0);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
      return tester.widget<Text>(find.textContaining('따라 말하기 완료').last).data!;
    }

    expect(await practice(), '따라 말하기 완료 · 100점 · 문장 단계가 올랐어요 · +4 XP · 기록했어요');
    expect(await practice(), '따라 말하기 완료 · 100점 · 기록했어요');
    expect(await practice(), '따라 말하기 완료 · 100점 · 오늘은 이 문장을 충분히 익혔어요 · 기록했어요');
  });
}
