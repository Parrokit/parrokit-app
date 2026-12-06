// 문장 추가 화면의 앞뒤 공백(정리 잡 반복 575).
//
// `add_sentence_controller.dart`의 `.trim()`을 하나씩 빼 봤더니 열여섯 곳 중
// 열한 곳이 빠져도 이 컨트롤러를 부르는 테스트가 다 통과했다. 빠지면 공백만
// 친 칸으로 저장 단추가 열리거나, 채우기가 공백뿐인 칸을 재료로 서버를 불러
// 하루 횟수를 버리거나, 손으로 적은 칸을 공백 하나 때문에 덮는다.
//
// 실행: flutter test test/core/content/add_sentence_trim_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/add_sentence_controller.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/core/shared/utils/action_failed_text.dart';

/// 채우기 요청을 받아 두고 정해 둔 답을 돌려준다.
class _Assist implements SentenceAssist {
  SentenceComplete answer = const SentenceComplete();
  final asked = <Map<String, String>>[];

  @override
  Future<SentenceComplete> complete({
    required String language,
    String text = '',
    String translation = '',
    String pronunciation = '',
    bool word = false,
  }) async {
    asked
        .add({'text': text, 'translation': translation, 'pron': pronunciation});
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late _Assist assist;
  late AddSentenceController c;

  setUp(() {
    assist = _Assist();
    c = AddSentenceController(language: '영어', assist: assist);
  });
  tearDown(() => c.dispose());

  test('공백만 친 원문·뜻으로는 저장할 수 없다', () {
    c.text.text = '   ';
    c.translation.text = '안녕';
    expect(c.blockedReason, sentenceNeededMessage);

    c.text.text = 'Hello';
    c.translation.text = '   ';
    expect(c.blockedReason, '뜻을 적어 주세요.');
  });

  test('저장할 값은 세 칸 다 공백을 뗀다', () {
    c.text.text = ' Hello ';
    c.translation.text = ' 안녕 ';
    c.pronunciation.text = ' 헬로 ';
    final built = c.build()!;
    expect([built.text, built.translation, built.pronunciation],
        ['Hello', '안녕', '헬로']);
  });

  test('공백뿐인 칸은 채울 재료가 아니다', () {
    for (final field in [c.text, c.translation, c.pronunciation]) {
      c.text.text = '';
      c.translation.text = '';
      c.pronunciation.text = '';
      field.text = '   ';
      expect(c.hasFillSource, isFalse);
      field.text = ' x ';
      expect(c.hasFillSource, isTrue);
    }
  });

  test('채우기는 세 칸 다 공백을 떼어 보낸다', () async {
    c.text.text = ' Hello ';
    await c.fill();
    expect(
        assist.asked.single, {'text': 'Hello', 'translation': '', 'pron': ''});

    // 뜻만 적었을 때·발음만 적었을 때도 떼어 보낸다.
    for (final (field, key) in [
      (c.translation, 'translation'),
      (c.pronunciation, 'pron'),
    ]) {
      assist.asked.clear();
      c.text.text = '';
      c.translation.text = '';
      c.pronunciation.text = '';
      field.text = ' 값 ';
      await c.fill();
      expect(assist.asked.single[key], '값', reason: key);
    }
  });

  test('자동으로 채운 값에 공백만 붙어도 다시 채울 수 있다', () async {
    assist.answer = const SentenceComplete(translation: '안녕');
    c.text.text = 'Hello';
    await c.fill();
    expect(c.translation.text, '안녕');

    // 손으로 끝에 공백만 붙였다. 아직 자동 값 그대로로 본다.
    c.translation.text = '안녕 ';
    assist.answer = const SentenceComplete(translation: '안녕하세요');
    await c.fill();
    expect(c.translation.text, '안녕하세요');
  });

  test('공백만 있는 칸은 비어 있는 것으로 보고 채운다', () async {
    assist.answer = const SentenceComplete(translation: '안녕');
    c.text.text = 'Hello';
    c.translation.text = '   ';
    await c.fill();
    expect(c.translation.text, '안녕');
  });

  // 한 번 자동으로 채운 뒤 지워서 공백만 남긴 칸. 자동 값과도 다르고 글자도
  // 없지만 빈 칸이니 다시 채운다. 자동으로 채운 적이 없으면 뒤쪽 비교가 대신
  // 잡아 줘서, 이 경우라야 앞쪽 `trim`이 하는 일이 보인다.
  test('자동으로 채웠다가 공백만 남기고 지운 칸도 다시 채운다', () async {
    assist.answer = const SentenceComplete(translation: '안녕');
    c.text.text = 'Hello';
    await c.fill();
    c.translation.text = '   ';
    assist.answer = const SentenceComplete(translation: '반가워');
    await c.fill();
    expect(c.translation.text, '반가워');
  });
}
