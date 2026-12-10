// 문장 활동이 바뀔 때 '루틴 바뀜' 알림(`revision`)을 언제 올리는지(정리 잡 반복
// 788, 참·거짓 뒤집기).
// 루틴을 켜고 끌 때만 올린다. 듣기·연습·메모는 올리지 않는다 - 이 알림을 듣는
// 쪽(서버 진도 맞추기, 앵무새 루틴 목록)이 다시 읽는다. 기본값이 뒤집히면 듣기
// 한 번마다 울려, 홈 무대가 듣는 동안 줄곧 다시 읽는다.
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('듣기·연습·메모는 루틴 바뀜을 알리지 않는다', () async {
    final before = SentenceActivityStore.revision.value;
    await SentenceActivityStore.incrementListen('a', 's1');
    await SentenceActivityStore.incrementPractice('a', 's1', score: 1);
    await SentenceActivityStore.setMemo('a', 's1', '메모');
    expect(SentenceActivityStore.revision.value, before);
  });

  test('루틴을 켜고 끄면 알린다', () async {
    final before = SentenceActivityStore.revision.value;
    await SentenceActivityStore.setRoutineEnabled('a', 's1', false);
    expect(SentenceActivityStore.revision.value, before + 1);
    await SentenceActivityStore.setRoutineEnabled('a', 's1', true);
    expect(SentenceActivityStore.revision.value, before + 2);
  });
}
