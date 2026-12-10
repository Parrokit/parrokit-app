// 기기에 적어 둔 목록을 읽는 머리가 **한 곳**에 있다(정리 잡 반복 114).
//
// 전에는 이 열한 줄이 저장소 셋(내 문장·내 낱말·연습 기록)에 거의 같게 있었다.
// 다른 것은 **낱개를 무엇으로 바꾸나** 하나뿐이었다.
//
// 이 머리는 전부 '망가진 글을 만나도 앱이 안 터지게' 하는 일이다. 한 곳만
// `try`나 `is! List`를 빠뜨리면 **그 저장소만 터지고**, 사람은 제 문장·낱말을
// 통째로 못 본다.
//
// 실행: flutter test test/core/content/json_list_prefs_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/json_list_prefs.dart';
import 'package:parrokit/core/content/practice_reminder.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 낱개를 글자로 바꾼다. 숫자나 빈 글은 버린다.
String? parseWord(Object? item) {
  if (item is! String || item.isEmpty) return null;
  return item;
}

void main() {
  Future<List<String>> read() => loadJsonListFromPrefs('k', parseWord);

  test('칸이 없으면 빈 목록이다', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await read(), isEmpty);
  });

  test('적어 둔 것을 읽는다', () async {
    SharedPreferences.setMockInitialValues({'k': '["가","나"]'});
    expect(await read(), ['가', '나']);
  });

  // 글이 JSON이 아니면(판이 바뀌다 반쯤 쓰였거나 손으로 건드렸거나) 터지지
  // 않고 빈 목록이다.
  test('JSON이 아니면 빈 목록이다', () async {
    SharedPreferences.setMockInitialValues({'k': '이건 JSON이 아니다'});
    expect(await read(), isEmpty);
  });

  test('목록이 아니면 빈 목록이다', () async {
    SharedPreferences.setMockInitialValues({'k': '{"가":1}'});
    expect(await read(), isEmpty);
    SharedPreferences.setMockInitialValues({'k': '12'});
    expect(await read(), isEmpty);
  });

  // 하나가 깨졌다고 나머지를 잃으면 안 된다.
  test('이상한 낱개만 버리고 나머지는 지킨다', () async {
    SharedPreferences.setMockInitialValues({'k': '["가",1,null,"","나"]'});
    expect(await read(), ['가', '나']);
  });

  // 바꾸다 터지는 낱개가 있어도 통째로 잃지 않게 try가 감싼다.
  test('바꾸다 터지면 빈 목록이다', () async {
    SharedPreferences.setMockInitialValues({'k': '["가"]'});
    final got = await loadJsonListFromPrefs<String>(
        'k', (_) => throw StateError('터짐'));
    expect(got, isEmpty);
  });

  // 알림 줄은 **공백만 적힌 것도 버린다**(알림에 띄울 것이 없다). 저장소
  // 셋과 다른 그 저장소만의 규칙이므로, 옮긴 뒤에도 남아 있는지 본다.
  test('알림 줄은 공백만 적힌 것을 버린다', () async {
    SharedPreferences.setMockInitialValues(
        {PracticeReminder.linesKey: '["Hello","   ","",null,"Bye"]'});
    expect(await PracticeReminder.loadLines(), ['Hello', 'Bye']);
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). `jsonDecode(raw)`와
    // `is! List`를 **함께** 보는 자리만 집는다(반복 107 — 넓게 잡으면 엉뚱한
    // 것을 집는다. `getString`만 보면 구글 드라이브 목록 읽기가 걸렸다).
    test('읽는 머리를 손으로 적은 곳이 더 늘지 않는다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) {
            final source = code(file.path);
            // 같은 머리만 집으려면 **칸 이름까지** 봐야 한다. `is! List`만
            // 보면 `progress_transfer.dart`의 `value is! List`(진행값 되돌리기)
            // 처럼 다른 일이 걸린다.
            return source.contains('final decoded = jsonDecode(raw);') &&
                source.contains('if (decoded is! List) return');
          })
          .map((file) => file.path)
          .toList()
        ..sort();
      // 반복 115에서 `practice_reminder.dart`까지 옮겼다. 이제 머리를 손으로
      // 적은 자리는 **없다** — 담은 파일 하나뿐이다. 새 자리가 생기면 여기서
      // 잡힌다.
      expect(owners, ['lib/core/content/json_list_prefs.dart']);
    });

    test('저장소 넷이 공용 머리를 쓴다', () {
      for (final path in [
        'lib/core/content/my_sentence_store.dart',
        'lib/core/content/my_word_store.dart',
        'lib/core/content/practice_log.dart',
        // 반복 115에서 더했다. 알림에 띄울 줄을 읽는다.
        'lib/core/content/practice_reminder.dart',
      ]) {
        expect(code(path), contains('loadJsonListFromPrefs('), reason: path);
      }
    });

    // 셋을 지키는 것은 이 네 가지다. 하나라도 빠지면 망가진 글에 터진다.
    test('네 가지 막음을 다 갖는다', () {
      final source = code('lib/core/content/json_list_prefs.dart');
      expect(source, contains('if (raw == null) return [];'));
      expect(source, contains('if (decoded is! List) return [];'));
      expect(source, contains('try {'));
      expect(source, contains('catch (_) {'));
      // 낱개가 null이면 그것만 버린다(통째로 버리지 않는다).
      expect(source, contains('if (parse(item) case final value?) value'));
    });
  });
}
