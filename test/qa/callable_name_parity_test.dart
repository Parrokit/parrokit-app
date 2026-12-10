// 앱이 부르는 서버 함수 이름이 서버에 실제로 있는가(정리 잡 반복 181).
//
// 앱은 서버 함수를 이름(`httpsCallable('…')`)으로 부른다. 서버에서 함수 이름을
// 바꾸거나 빼면 앱 쪽 부르기는 `not-found`로 넘어진다. 그런데 부르는 쪽 여럿이
// **실패를 조용히 넘긴다**(연습 보상·레벨 보따리 '실패는 조용히 넘어간다',
// 사용량 조회) - 보상이 안 들어와도 아무도 모른다. 이름을 서버와 맞추는 테스트가
// 없었다. 스물네 이름이 모두 맞는 지금을 묶는다.
//
// 실행: flutter test test/qa/callable_name_parity_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// `httpsCallable(…)` 괄호 안의 이름 글자들(삼항 `a ? 'x' : 'y'`, 줄바꿈 포함).
final _callableArgs = RegExp(r'httpsCallable\(([^)]*)\)');
final _nameLiteral = RegExp(r"'([a-z][A-Za-z0-9]+)'");

/// R2는 이름을 받아 부르는 도우미(`_call('r2…')`)를 둔다.
const _r2Service =
    'lib/core/infrastructure/services/cloud/r2_storage_service.dart';
final _r2Helper = RegExp(r"_call\(\s*'([A-Za-z0-9]+)'");

Set<String> _appCallableNames() {
  final names = <String>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final code = _code(entity.path);
    for (final call in _callableArgs.allMatches(code)) {
      names.addAll(
          _nameLiteral.allMatches(call.group(1)!).map((m) => m.group(1)!));
    }
    if (entity.path == _r2Service) {
      names.addAll(_r2Helper.allMatches(code).map((m) => m.group(1)!));
    }
  }
  return names;
}

/// 서버가 내보내는 불러 쓰는 함수 이름. `index.ts`가 다시 내보내는 모듈만 센다
/// (거기 없으면 배포되지 않는다).
Set<String> _serverCallableNames() {
  final index = File('functions/src/index.ts').readAsStringSync();
  final modules = RegExp(r'export \* from "\./([A-Za-z0-9]+)"')
      .allMatches(index)
      .map((m) => m.group(1)!);
  final names = <String>{};
  for (final module in modules) {
    final source = File('functions/src/$module.ts').readAsStringSync();
    names.addAll(
        RegExp(r'export const (\w+)\s*=\s*(?:functions\.https\.)?onCall\(')
            .allMatches(source)
            .map((m) => m.group(1)!));
  }
  return names;
}

void main() {
  test('앱이 부르는 서버 함수가 모두 서버에 있다', () {
    final missing = _appCallableNames().difference(_serverCallableNames());
    expect(missing, isEmpty,
        reason: '서버에 없는 이름이다. 서버에서 이름을 바꿨거나 index.ts에서 빠졌다');
  });

  test('httpsCallable에 이름 대신 값을 넘기는 곳은 R2 도우미뿐이다', () {
    // 이름을 변수로 넘기면 위 검사가 못 본다. 그런 곳이 늘면 여기서 알린다.
    final dynamicCalls = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final call in _callableArgs.allMatches(_code(entity.path))) {
        if (!_nameLiteral.hasMatch(call.group(1)!)) {
          dynamicCalls.add(entity.path);
        }
      }
    }
    expect(dynamicCalls, [_r2Service]);
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 여러 꼴의 부르기를 실제로 찾는다', () {
    final app = _appCallableNames();
    // 한 줄, 줄바꿈, 삼항, R2 도우미.
    expect(
        app,
        containsAll([
          'grantPracticeReward',
          'generateCaptions',
          'buyAssistCredits',
          'buyExampleCredits',
          'r2SignUpload'
        ]));
    expect(app.length, greaterThanOrEqualTo(24));
    final server = _serverCallableNames();
    // v2 `onCall(`와 v1 `functions.https.onCall(` 둘 다.
    expect(server, containsAll(['generateTts', 'createNaverCustomToken']));
    // 불러 쓰는 함수가 아닌 것(Firestore 방아쇠)은 세지 않는다.
    expect(server, isNot(contains('onCommunityCommentCreated')));
  });
}
