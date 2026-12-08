// 문장 복습 기록(사용자 요청 2026-12-02: "문장도 단어처럼 복습").
//
// 단어와 같은 권(`SpacedReviewBook`)을 쓰므로 간격이 같은 규칙으로 벌어지고,
// 두 기록은 서로 섞이지 않는다.
//
// 실행: flutter test test/core/content/sentence_review_store_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/default_conversation_sentences.dart';
import 'package:parrokit/core/content/sentence_review_store.dart';
import 'package:parrokit/core/content/word_review_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

DefaultConversationSentence _s(String id) => DefaultConversationSentence(
    id: id,
    language: '영어',
    text: 'text $id',
    translation: '뜻 $id',
    pronunciation: '',
    topic: '일상');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final now = DateTime(2026, 12, 2, 21);

  test('단어와 같은 간격으로 벌어진다', () async {
    final word = await WordReviewStore.record('me', 'x',
        rating: ReviewRating.known, now: now);
    final sentence = await SentenceReviewStore.record('me', 'x',
        rating: ReviewRating.known, now: now);
    expect(sentence.intervalDays, word.intervalDays);
    expect(sentence.dueAt, word.dueAt);
    expect(sentence.step, 1);

    final easy = await SentenceReviewStore.record('me', 'y',
        rating: ReviewRating.easy, now: now);
    expect(easy.intervalDays, WordReviewStore.easyFirstInterval);
    final again = await SentenceReviewStore.record('me', 'x',
        rating: ReviewRating.again, now: now);
    expect(again.step, 0);
    expect(again.dueAt, now, reason: "'다시'는 오늘 다시 본다");
  });

  test('단어 기록·다른 계정과 섞이지 않는다', () async {
    await SentenceReviewStore.record('me', 's1',
        rating: ReviewRating.known, now: now);
    expect((await WordReviewStore.loadAll('me')).containsKey('s1'), isFalse);
    expect((await SentenceReviewStore.loadAll('other')), isEmpty);
    expect((await SentenceReviewStore.loadAll('me')).keys, ['s1']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('${SentenceReviewStore.keyPrefix}me'), isNotNull);
  });

  test('기록하면 알림이 오른다(목록이 다시 센다)', () async {
    final before = SentenceReviewStore.revision.value;
    await SentenceReviewStore.record('me', 's1',
        rating: ReviewRating.known, now: now);
    expect(SentenceReviewStore.revision.value, before + 1);
  });

  test('오늘 볼 문장: 기한 지난 것부터, 처음 보는 것은 뒤, 미래 기한은 빼고', () async {
    await SentenceReviewStore.record('me', 'past',
        rating: ReviewRating.again, now: now.subtract(const Duration(days: 2)));
    await SentenceReviewStore.record('me', 'future',
        rating: ReviewRating.known, now: now);
    final reviews = await SentenceReviewStore.loadAll('me');
    final due = SentenceReviewStore.dueSentences(
        [_s('new'), _s('future'), _s('past')], reviews, now);
    expect([for (final s in due) s.id], ['past', 'new']);
  });
}
