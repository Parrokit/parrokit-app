// 목록에 보여 줄 요약을 **한 곳에서 만든다**(정리 잡 반복 123).
//
// 전에는 `content.length > 50 ? '${content.substring(0, 50)}...' : content`가
// 글 쓰기·글 고치기·질문 쓰기 셋에 같게 있었고 50도 세 번 손으로 적혀 있었다.
// **서버도 같은 요약을 만든다**(`functions/src/questionInput.ts`의
// `SNIPPET_LENGTH`). 길이가 어긋나면 **콜러블로 올린 질문과 앱이 만든 글이
// 목록에서 다르게 잘린다.**
//
// 실행: flutter test test/features/community/post_snippet_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/domain/validators/post_validator.dart';

void main() {
  group('요약 만들기', () {
    test('길이를 넘지 않으면 그대로 둔다', () {
      expect(PostValidator.postSnippet(''), '');
      expect(PostValidator.postSnippet('짧은 글'), '짧은 글');
      final exact = '가' * PostValidator.snippetMaxLength;
      expect(PostValidator.postSnippet(exact), exact,
          reason: '딱 맞으면 자르지 않는다');
    });

    test('넘치면 자르고 점 셋을 붙인다', () {
      final long = '가' * (PostValidator.snippetMaxLength + 1);
      final snippet = PostValidator.postSnippet(long);
      expect(snippet.length, PostValidator.snippetMaxLength + 3);
      expect(snippet.endsWith('...'), isTrue);
      expect(snippet.substring(0, PostValidator.snippetMaxLength),
          long.substring(0, PostValidator.snippetMaxLength));
    });

    test('줄바꿈도 그대로 센다', () {
      final long = '${'가' * 40}\n${'나' * 40}';
      expect(PostValidator.postSnippet(long).length,
          PostValidator.snippetMaxLength + 3);
    });
  });

  // 서버가 만드는 요약과 길이가 같아야 한다.
  test('길이가 서버와 같다', () {
    final ts = File('functions/src/questionInput.ts').readAsStringSync();
    final m = RegExp(r'(?:export )?const SNIPPET_LENGTH = (\d+);').firstMatch(ts);
    expect(m, isNotNull, reason: '서버 SNIPPET_LENGTH를 찾지 못했다');
    expect(PostValidator.snippetMaxLength, int.parse(m!.group(1)!));
  });

  // 서버도 넘칠 때만 자르고 `...`을 붙인다. 꼴이 갈라지면 한쪽만 점이 붙는다.
  test('서버도 같은 꼴로 만든다', () {
    final ts = File('functions/src/questionInput.ts')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    expect(ts, contains('content.length > SNIPPET_LENGTH'));
    expect(ts, contains(r'${content.substring(0, SNIPPET_LENGTH)}...'));
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101·122). 커뮤니티 전체를
    // 훑는다.
    test('커뮤니티 어디에도 손으로 자르지 않는다', () {
      final offenders = Directory('lib/features/community')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.path !=
              'lib/features/community/shell/domain/validators/post_validator.dart')
          .where((file) => code(file.path).contains('substring(0, 50)'))
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('셋이 공용 것을 부른다', () {
      for (final path in [
        'lib/features/community/shell/domain/usecases/post/add_post_usecase.dart',
        'lib/features/community/shell/domain/usecases/post/edit_post_usecase.dart',
        'lib/features/community/shell/domain/usecases/question/add_question_usecase.dart',
      ]) {
        expect(code(path), contains('PostValidator.postSnippet(content)'),
            reason: path);
      }
    });

    test('만드는 곳이 한 곳뿐이다', () {
      final source = code(
          'lib/features/community/shell/domain/validators/post_validator.dart');
      expect('static String postSnippet('.allMatches(source).length, 1);
      // 길이도 한 곳에서 꺼낸다.
      expect(source, contains('content.substring(0, snippetMaxLength)'));
    });
  });
}
