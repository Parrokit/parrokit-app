// 문장 점수·기록의 경계값(정리 잡 반복 757, 경계 변이 훑기 다음 후보).
// - 연습으로 오늘 몫(sentenceDailyPointCap)을 다 채운 문장은 들어도 친밀도
//   점수를 더 받지 않는다. 들은 횟수는 그대로 센다.
// - '연습이 필요한 문장'은 들은 횟수의 1/3보다 **적게** 따라 말한 문장이다.
//   딱 1/3이면 넣지 않는다.
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/default_conversation_sentences.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:parrokit/core/content/sentence_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('연습으로 오늘 몫을 채운 문장은 들어도 점수가 오르지 않는다', () async {
    final now = DateTime(2026, 12, 8, 10);
    await SentenceActivityStore.incrementPractice('a', 's1',
        score: 1, now: now);
    await SentenceActivityStore.incrementPractice('a', 's1',
        score: 1, now: now);
    final full = await SentenceActivityStore.load('a', 's1');
    expect(full.pointsToday(now), sentenceDailyPointCap);

    await SentenceActivityStore.incrementListen('a', 's1', now: now);
    final after = await SentenceActivityStore.load('a', 's1');

    expect(after.listenCount, 1, reason: '들은 횟수는 언제나 센다');
    expect(after.listenScore, 0);
    expect(after.pointsToday(now), sentenceDailyPointCap);
  });

  test('몫이 한 점 남았으면 들어서 그 한 점을 받는다', () async {
    final now = DateTime(2026, 12, 8, 10);
    await SentenceActivityStore.incrementPractice('a', 's1',
        score: 1, now: now);
    await SentenceActivityStore.incrementPractice('a', 's1',
        score: 0.7, now: now);
    expect((await SentenceActivityStore.load('a', 's1')).pointsToday(now),
        sentenceDailyPointCap - 1);

    await SentenceActivityStore.incrementListen('a', 's1', now: now);
    final after = await SentenceActivityStore.load('a', 's1');
    expect(after.listenScore, 1);
    expect(after.pointsToday(now), sentenceDailyPointCap);
  });

  test('들은 횟수의 1/3과 같게 따라 말했으면 연습이 필요한 문장이 아니다', () {
    DefaultConversationSentence sentence(String id) =>
        DefaultConversationSentence(
            id: id,
            language: '영어',
            text: id,
            translation: '',
            pronunciation: '',
            topic: '');
    final summary = SentenceHistorySummary.build([
      sentence('even'),
      sentence('less'),
    ], const {
      'even': SentenceActivity(listenCount: 6, practiceCount: 2),
      'less': SentenceActivity(listenCount: 6, practiceCount: 1),
    });

    expect(summary.needsWork.map((i) => i.sentence.id), ['less']);
  });
}
