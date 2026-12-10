// 글 쓰기 검사가 빈칸만 든 내용·주제를 빈 것으로 보는지(정리 잡 반복 883).
//
// `post_validator_test.dart`는 제목만 빈칸('   ')으로 보고 내용·주제는 빈 글('')로만
// 봐서, 내용·주제 쪽 `.trim()`을 빼도 통과했다 - 그러면 빈칸만 적은 내용이나 주제로
// 글이 올라간다. (그 파일에는 사용자의 커밋 안 된 고침이 있어 따로 둔다.)
//
// 실행: flutter test test/features/community/shell/domain/validators/post_validator_blank_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/domain/validators/post_validator.dart';

void main() {
  void expectMessage(void Function() call, String message) => expect(
      call,
      throwsA(isA<ArgumentError>()
          .having((e) => e.message, 'message', message)));

  test('빈칸만 든 내용은 내용이 없는 것으로 본다', () {
    expectMessage(
        () => PostValidator.validateForCreate(
            title: '제목', content: '  \n ', category: '자유', tags: const []),
        '내용을 적어 주세요.');
  });

  test('빈칸만 든 주제는 고르지 않은 것으로 본다', () {
    expectMessage(
        () => PostValidator.validateForCreate(
            title: '제목', content: '내용', category: '   ', tags: const []),
        '주제를 골라 주세요.');
  });

  // 한도와 꼭 같으면 받는다(정리 잡 반복 939). 태그 수·태그 길이 검사를 `>`에서 `>=`로
  // 바꿔도 통과했다 - 바뀌면 **안내는 '20개까지'·'10글자 이하'인데 꼭 그만큼 적으면
  // 글이 안 올라간다.**
  test('태그 20개, 10글자 태그는 받고 21개, 11글자는 막는다', () {
    void create(List<String> tags) => PostValidator.validateForCreate(
        title: '제목', content: '내용', category: '자유', tags: tags);
    final twenty = [for (var i = 0; i < PostValidator.maxTags; i++) '태그$i'];
    create(twenty);
    create(['가' * PostValidator.maxTagLength]);
    expect(() => create([...twenty, '하나 더']), throwsArgumentError);
    expect(() => create(['가' * (PostValidator.maxTagLength + 1)]),
        throwsArgumentError);
  });
}
