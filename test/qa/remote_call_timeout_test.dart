// 서버를 부르는 모든 자리에 기다릴 시간이 정해져 있다(5차 447).
//
// 같은 결함이 세 번 났다. 목소리 목록(395), 챗봇 사용량(429), 뜻 채우기
// 횟수(446). 모두 응답이 안 오면 돌아가는 표시가 영영 남았고, 사용자는
// 화면에 갇혔다. 세 번을 고친 뒤 lib 전체를 훑어 16곳을 막았으므로,
// 앞으로 새로 생기는 자리는 이 테스트가 잡는다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/remote_call_timeout.dart';

/// `.call(...)`의 닫는 괄호 위치를 찾는다(제네릭과 중첩 괄호가 있다).
final _callPattern = RegExp(r'(?<!\?)\.call\s*(<.*?>)?\s*\(');

int _closingParen(String source, int openAfter) {
  var i = openAfter;
  var depth = 1;
  while (i < source.length && depth > 0) {
    if (source[i] == '(') depth++;
    if (source[i] == ')') depth--;
    i++;
  }
  return i;
}

List<String> _callsWithoutWait() {
  final found = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final source = entity.readAsStringSync();
    if (!source.contains('httpsCallable')) continue;
    // httpsCallable(options: ...)로 시간을 정하는 것도 인정한다.
    final optionTimeout =
        source.replaceAll(' ', '').contains('HttpsCallableOptions(timeout:');
    for (final match in _callPattern.allMatches(source)) {
      final end = _closingParen(source, match.end);
      final after = source.substring(end, (end + 40).clamp(0, source.length));
      if (after.contains('.timeout(')) continue;
      if (optionTimeout) continue;
      final line = source.substring(0, match.start).split('\n').length;
      found.add('${entity.path}:$line');
    }
  }
  return found;
}

void main() {
  test('서버 호출에 기다릴 시간이 빠진 자리가 없다', () {
    expect(
      _callsWithoutWait(),
      isEmpty,
      reason: '.timeout(shortCallTimeout) 또는 .timeout(generateCallTimeout)을 붙인다',
    );
  });

  test('묻는 일은 짧게, 만드는 일은 길게 기다린다', () {
    expect(shortCallTimeout, lessThan(generateCallTimeout));
    // 너무 짧으면 멀쩡히 되던 것도 실패로 보인다.
    expect(shortCallTimeout.inSeconds, greaterThanOrEqualTo(10));
  });

  // 위 테스트는 **파일 둘만** 보고 있었다. 그래서 목소리 목록이 15초를 손으로
  // 적어 둔 것을 못 잡았다 — **그 목소리 목록(5차 395)이 바로 이 공용 값을
  // 만들게 한 세 결함 중 하나**다(이 파일 머리에 적혀 있다).
  //
  // 이제 **lib 전체**를 본다(반복 101·122에서 배운 대로 자리를 이름으로 적지
  // 않고 범위로). 값이 달라서 따로 두는 것(만들기 30초, 몫 사기 40초)은
  // 그대로 두고, **공용 값과 같은 수를 손으로 적은 것만** 잡는다
  // (정리 잡 반복 129).
  test('공용 값과 같은 기다림을 손으로 적지 않는다', () {
    final shared = {
      shortCallTimeout.inSeconds: 'shortCallTimeout',
      generateCallTimeout.inSeconds: 'generateCallTimeout',
    };
    final declaration =
        RegExp(r'\w*[Tt]imeout\s*=\s*(?:const\s+)?Duration\(seconds:\s*(\d+)\)');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      // 공용 값을 **선언하는** 자리는 당연히 숫자를 적는다.
      if (entity.path == 'lib/core/shared/utils/remote_call_timeout.dart') {
        continue;
      }
      // 문장 주소 가져오기는 **우리 서버가 아니다**(구글 시트 같은 남의
      // 주소에서 CSV를 내려받는다). 공용 값은 '우리 서버를 부를 때'의
      // 기다림이고, 그것을 늘리면(깨어나는 첫 호출 때문에 8초 → 15초가
      // 그랬다) 남의 주소 내려받기까지 따라 늘어난다. 지금 값이 같은 것은
      // 우연이라, 묶지 않고 여기서 뺀다(정리 잡 반복 129).
      if (entity.path == 'lib/core/content/sentence_url_import.dart') {
        continue;
      }
      final code = entity
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      for (final match in declaration.allMatches(code)) {
        final seconds = int.parse(match.group(1)!);
        final name = shared[seconds];
        if (name == null) continue;
        offenders.add('${entity.path}: ${match.group(0)} → $name을 쓴다');
      }
    }
    expect(offenders, isEmpty);
  });

  test('조회에 기다릴 시간을 화면마다 따로 적지 않는다(5차 454)', () {
    // 뜻 채우기와 챗봇이 저마다 8초를 적어 둬서, 서버가 깨어나는 첫
    // 호출에서 거의 늘 접혔다. 둘 다 공용 값을 가져온다.
    for (final path in [
      'lib/core/content/cloud_sentence_assist.dart',
      'lib/features/content-studio/chat-bot/presentation/chat_bot_provider.dart',
    ]) {
      final code = File(path)
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('///'))
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      expect(code, contains('usageTimeout = shortCallTimeout'), reason: path);
      expect(code.contains('Duration(seconds: 8)'), isFalse, reason: path);
    }

    // 세 결함 중 첫째(목소리 목록, 395)도 이제 공용 값에서 꺼낸다(반복 129).
    final voices = File(
            'lib/features/content-studio/tts/presentation/providers/tts_provider.dart')
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
    expect(voices, contains('voicesTimeout = shortCallTimeout'));
  });
}
