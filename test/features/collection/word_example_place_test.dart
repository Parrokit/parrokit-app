// 받은 예문을 예문 칸에 놓는 일을 한 곳에 둔다(정리 잡 반복 184).
//
// 단어 추가 시트와 고치기 창이 빈 칸 찾기·채우기·뒤에 붙이기·못 받았을 때의
// 말을 글자 그대로 두 벌 들고 있었다. 두 파일 주석에 같은 결함 번호(5차 506·
// 507·513)가 따로 적혀 있었다 - 한쪽만 고치면 비대칭이 생기는 꼴.
//
// 실행: flutter test test/features/collection/word_example_place_test.dart
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_example_fill.dart';

const _dir = 'lib/features/collection/shell/presentation/widgets';
const _addSheet = '$_dir/word_collection_preview.dart';
const _editSheet = '$_dir/word_edit_sheet.dart';
const _helper = '$_dir/word_example_fill.dart';

List<TextEditingController> _controllers(List<String> texts) =>
    [for (final t in texts) TextEditingController(text: t)];

List<String> _texts(List<TextEditingController> cs) =>
    [for (final c in cs) c.text];

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

const _three = [
  SuggestedExample(text: 'a', translation: '가'),
  SuggestedExample(text: 'b', translation: '나'),
  SuggestedExample(text: 'c', translation: '다'),
];

void main() {
  group('칸 놓기', () {
    test('빈 칸부터 채우고 남으면 뒤에 붙인다', () {
      final texts = _controllers(['x', '', ' ']);
      final meanings = _controllers(['엑스', '', '']);
      var appended = 0;
      placeSuggestedExamples(
        examples: _three,
        emptySlots: emptyExampleSlots(texts),
        texts: texts,
        meanings: meanings,
        maxCount: 10,
        onAppend: () => appended++,
      );
      expect(_texts(texts), ['x', 'a', 'b', 'c']);
      expect(_texts(meanings), ['엑스', '가', '나', '다']);
      expect(appended, 1, reason: '뒤에 붙인 만큼만 부른다(출처 칸이 같이 는다)');
    });

    test('뒤에 붙일 때는 상한에서 멈춘다', () {
      final texts = _controllers(['x', 'y']);
      final meanings = _controllers(['', '']);
      var appended = 0;
      placeSuggestedExamples(
        examples: _three,
        emptySlots: const [],
        texts: texts,
        meanings: meanings,
        maxCount: 3,
        onAppend: () => appended++,
      );
      expect(_texts(texts), ['x', 'y', 'a']);
      expect(meanings.length, 3);
      expect(appended, 1);
    });

    test('빈 칸 찾기와 글 있는 예문은 앞뒤 공백을 뗀다', () {
      final texts = _controllers(['  ', ' hi ', '', 'yo']);
      expect(emptyExampleSlots(texts), [0, 2]);
      expect(filledExampleTexts(texts), ['hi', 'yo']);
    });
  });

  // 반복 185: 예문 단추가 막혔는지·몇 개까지 물을지도 두 벌이었다.
  group('막힘과 물을 개수', () {
    test('막힌 까닭: 바닥, 상한 모름, 다 참, 안 참', () {
      expect(
          examplesBlockedText(
              exhausted: true, maxPerWord: 3, texts: _controllers([])),
          exampleQuotaExhaustedText);
      expect(
          examplesBlockedText(
              exhausted: false,
              maxPerWord: null,
              texts: _controllers(['a', 'b', 'c'])),
          isNull,
          reason: '상한을 모르면 상한으로 막지 않는다');
      expect(
          examplesBlockedText(
              exhausted: false,
              maxPerWord: 3,
              texts: _controllers(['a', 'b', 'c'])),
          exampleFillCapText(3));
      expect(
          examplesBlockedText(
              exhausted: false,
              maxPerWord: 3,
              texts: _controllers(['a', 'b', ' '])),
          isNull,
          reason: '빈 칸이 있으면 채울 수 있다');
    });

    test('물을 개수: 막히면 null, 아니면 빈 칸과 남은 자리', () {
      expect(
          exampleAskRoom(
              remainingToday: 0, maxPerWord: 5, texts: _controllers([''])),
          isNull);
      expect(
          exampleAskRoom(
              remainingToday: 9,
              maxPerWord: 2,
              texts: _controllers(['a', 'b'])),
          isNull);
      expect(
          exampleAskRoom(
              remainingToday: 9,
              maxPerWord: 5,
              texts: _controllers(['a', '', ''])),
          4,
          reason: '빈 칸 둘 + 더 둘 자리 둘');
      expect(
          exampleAskRoom(
              remainingToday: 9,
              maxPerWord: 2,
              texts: _controllers(['a', 'b', 'c', ''])),
          1,
          reason: '상한을 넘게 들고 있어도 빈 칸이 있으면 적어도 하나');
      expect(
          exampleAskRoom(
              remainingToday: null, maxPerWord: null, texts: _controllers([])),
          examplesMaxCount,
          reason: '상한을 모르면 앱 상한까지');
    });
  });

  group('두 시트가 같은 길을 쓴다', () {
    test('둘 다 공용 함수를 부르고 제 반복문이 없다', () {
      for (final path in [_addSheet, _editSheet]) {
        final code = _code(path);
        expect(code, contains('placeSuggestedExamples('), reason: path);
        expect(code, contains('emptyExampleSlots('), reason: path);
        expect(code,
            contains('assistErrorNote(e, fallback: exampleFillFailedNote)'),
            reason: path);
        expect(code, isNot(contains('var slot = 0;')), reason: path);
        expect(code, contains('exampleAskRoom('), reason: path);
        expect(code, contains('examplesBlockedText('), reason: path);
        // 반복 185 전의 손계산이 남지 않았다.
        expect(code, isNot(contains('emptySlots.length + room')), reason: path);
      }
    });

    test('고치기 창은 붙일 때 출처 칸도 늘린다', () {
      // 안 늘리면 예문·뜻·출처 목록 길이가 어긋나 저장할 때 자리가 밀린다.
      expect(_code(_editSheet),
          contains("onAppend: () => _exampleSources.add('')"));
    });

    test('못 받았을 때의 말은 한 곳에만 있다', () {
      final owners = <String>[
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File &&
              entity.path.endsWith('.dart') &&
              _code(entity.path).contains("'예문을 받지 못했어요."))
            entity.path,
      ];
      expect(owners, [_helper]);
    });
  });
}
