// 받은 예문을 예문 칸에 놓는 일(정리 잡 반복 184).
//
// 단어 추가 시트(`word_collection_preview`)와 고치기 창(`word_edit_sheet`)이 예문
// 채우기를 저마다 적고 있었다 - 빈 칸 찾기, 빈 칸부터 채우고 남으면 상한까지 뒤에
// 붙이기, 못 받았을 때의 말까지 글자 그대로 두 벌. 두 파일 주석에 같은 결함
// 번호(5차 506·507·513)가 따로 적혀 있다 - 한쪽만 고치면 비대칭이 생기는 꼴이다.
//
// 여기는 **칸 놓기만** 한다. 서버에 묻기·`setState`·`mounted`는 화면 몫이다
// (반복 104와 같은 까닭: 공용 함수는 위젯이 살아 있는지 모른다).

import 'package:flutter/widgets.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

/// 예문을 못 받았을 때 시트에 적는 말.
const String exampleFillFailedNote = '예문을 받지 못했어요. 잠시 뒤 다시 해 주세요.';

/// 글이 빈 예문 칸의 자리.
List<int> emptyExampleSlots(List<TextEditingController> texts) => [
      for (final (index, c) in texts.indexed)
        if (c.text.trim().isEmpty) index,
    ];

/// 글이 있는 예문(앞뒤 공백을 뗀 것).
List<String> filledExampleTexts(List<TextEditingController> texts) => [
      for (final c in texts)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ];

/// 받은 [examples]를 [emptySlots]부터 채우고, 남으면 [maxCount]까지 뒤에 붙인다.
///
/// 뒤에 붙일 때마다 [onAppend]를 부른다 - 고치기 창은 예문마다 출처 칸을 함께
/// 들고 있어 그 칸도 하나 늘린다.
void placeSuggestedExamples({
  required List<SuggestedExample> examples,
  required List<int> emptySlots,
  required List<TextEditingController> texts,
  required List<TextEditingController> meanings,
  required int maxCount,
  VoidCallback? onAppend,
}) {
  var slot = 0;
  for (final example in examples) {
    if (slot < emptySlots.length) {
      final at = emptySlots[slot];
      texts[at].text = example.text;
      meanings[at].text = example.translation;
    } else {
      if (texts.length >= maxCount) break;
      texts.add(TextEditingController(text: example.text));
      meanings.add(TextEditingController(text: example.translation));
      onAppend?.call();
    }
    slot++;
  }
}
