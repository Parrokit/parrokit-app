// 낱말 고치기. 낱말·뜻·발음·유의어·예문을 한 화면에서 고친다(5차 469).
//
// 언어도 2026-11-29(6차 반복 71, 사용자 요청)에 더했다. 낱말은 보고 있던
// 언어 탭으로 저장되므로, 영어 탭에서 일본어 낱말을 넣으면 영어로 들어갔다.
//
// 낱말 자체는 2026-11-29(6차 반복 70, 사용자 요청)에 더했다. 그전에는 오타를
// 고치려면 지우고 다시 넣어야 했고, 그러면 새 id가 생겨 복습 기록이 날아갔다.
// 문장 쪽은 처음부터 글을 고칠 수 있었다(MySentenceStore.update) - 그쪽과
// 같은 결로 맞춘다: id는 그대로 두고, 같은 낱말이 이미 있으면 막는다.
//
// 전에는 항목마다 작은 창이 따로 떴다. 뜻 고치기, 발음 적기, 유의어 적기,
// 예문 하나씩 고치기가 각각 다른 시기에 붙은 탓이다. 한 낱말을 손보려면
// 창을 네 번 열었다 닫아야 했다.
//
// 저장은 한 번에 한다(MyWordStore.saveEdits).
//
// 자동 채우기도 여기 둔다(5차 470, 사용자 지적). 상세에만 있었더니, 예문을
// 손보러 이 창에 들어온 사람이 자동으로 받으려면 창을 닫고 나가야 했다.

import 'package:flutter/material.dart';
import 'package:parrokit/core/shared/widgets/assist_icon.dart';
import 'package:parrokit/core/content/assist_usage_text.dart';
import 'package:provider/provider.dart';
import 'package:parrokit/core/content/cloud_sentence_assist.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/core/shared/theme/app_radius.dart';
import 'package:parrokit/core/shared/theme/components/inputs/app_input_theme.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';
import 'package:parrokit/core/shared/theme/app_spacing.dart';
import 'package:parrokit/core/shared/utils/action_failed_text.dart';
import 'package:parrokit/core/shared/theme/components/typography/app_texts_theme.dart';
import 'package:parrokit/core/shared/utils/optional_field_label.dart';
import 'package:parrokit/core/shared/widgets/app_bottom_sheet.dart';
import 'package:parrokit/core/shared/widgets/learning_language_picker.dart';
import 'package:parrokit/core/shared/widgets/sheet_scroll_body.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/example_count_sheet.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/word_collection_preview.dart';

/// 고치기 시트를 연다. 저장했으면 바뀐 낱말을 돌려준다.
Future<MyWord?> showWordEditSheet(
  BuildContext context, {
  required MyWord word,
  required String accountId,
  SentenceAssist? assist,
}) =>
    showAppSheet<MyWord>(
      context: context,
      builder: (_) => WordEditSheet(
        word: word,
        accountId: accountId,
        assist: assist,
      ),
    );

class WordEditSheet extends StatefulWidget {
  const WordEditSheet({
    super.key,
    required this.word,
    required this.accountId,
    this.assist,
  });

  final MyWord word;
  final String accountId;

  /// 테스트에서 가짜를 넣는 자리. 비우면 서버를 부른다.
  final SentenceAssist? assist;

  @override
  State<WordEditSheet> createState() => _WordEditSheetState();
}

class _WordEditSheetState extends State<WordEditSheet> {
  /// 어느 언어에 둘지. 아는 언어가 아니면(백업에서 들어온 낱말 등) 그대로
  /// 들고 있다가 그대로 저장한다 - 고르지 않은 언어로 옮기지 않는다.
  late String _language = widget.word.language;
  late final _word = TextEditingController(text: widget.word.word);
  late final _meaning = TextEditingController(text: widget.word.meaning);
  late final _pronunciation =
      TextEditingController(text: widget.word.pronunciation);
  late final _synonymInput = TextEditingController();
  late List<String> _synonyms = [...widget.word.synonyms];

  /// 예문마다 원문·뜻 입력칸을 짝으로 둔다. 문장에서 저장한 예문은
  /// 그 문장과의 연결(sourceSentenceId)을 그대로 들고 간다.
  late final List<TextEditingController> _exampleTexts = [
    for (final e in widget.word.examples) TextEditingController(text: e.text),
  ];
  late final List<TextEditingController> _exampleMeanings = [
    for (final e in widget.word.examples)
      TextEditingController(text: e.translation),
  ];
  late final List<String> _exampleSources = [
    for (final e in widget.word.examples) e.sourceSentenceId,
  ];

  late final SentenceAssist _assist = widget.assist ??
      // 앱에 하나 있는 것을 받는다(5차 564). 없는 곳(테스트)에서는 새로 만든다.
      context.read<CloudSentenceAssist?>() ??
      CloudSentenceAssist();

  bool _saving = false;
  bool _filling = false;
  bool _fillingExamples = false;

  /// 오늘 남은 횟수. 이 창은 열릴 때 한 번 물어본다(5차 473).
  /// 전에는 아예 묻지 않아서, 다 쓴 뒤에도 단추가 눌렸다.
  /// 앱이 이미 받아 둔 숫자가 있으면 그것으로 먼저 보여 준다(5차 565).
  ///
  /// 한도 조회는 앱에 하나뿐이라 다른 화면이 받아 둔 값이 있다. 그걸
  /// 두고도 '횟수 확인 중…'에 묶어 두고 단추를 막았다. 서버가 쉬다
  /// 깨면 조회가 15초씩 두 번 걸려서, 아는 값을 들고 30초를 기다렸다.
  late bool _usageChecked = _assist.dailyLimit != null;

  /// 아직 횟수를 묻는 중인지. 묻는 동안에는 채우기 단추를 막는다(5차 515).
  /// 한도를 모르는 채로 누르면 다 쓴 사람도 눌러 본 뒤에야 막혔다는 걸
  /// 알게 된다. 성공이든 실패든 한 번 끝나면 다시 열어 준다.
  /// 이미 아는 값이 있으면 기다리지 않는다(5차 565).
  late bool _usageLoading = _assist.dailyLimit == null;

  /// 오늘 뜻·발음 채우기를 몇 번 썼나. **추가 시트의 _assistUsed와 같은
  /// 식이어야 한다**(6차 반복 72). 식이 갈라지면 두 창이 같은 수를 다르게
  /// 말한다 - 5차 546에서 겪은 것이고, 아직 한 번 남은 줄 알고 누르면 돈
  /// 주고 산 몫이 깎인다.
  int? get _assistUsed => assistUsedToday(
        limit: _assist.dailyLimit,
        remaining: _assist.remainingToday,
        credits: _assist.assistCredits ?? 0,
      );

  /// 오늘 예문을 몇 개 만들었나. 뜻·발음과 다른 한도다.
  int? get _examplesUsed => assistUsedToday(
        limit: _assist.exampleDailyLimit,
        remaining: _assist.examplesRemainingToday,
        credits: _assist.exampleCredits ?? 0,
      );

  bool get _exhausted => _usageChecked &&
      assistExhausted(
        used: _assistUsed,
        limit: _assist.dailyLimit,
        credits: _assist.assistCredits ?? 0,
      );

  /// 오늘 예문을 다 만들었나. 뜻·발음 채우기 횟수와는 다른 한도다.
  bool get _examplesExhausted =>
      _usageChecked && _assist.examplesRemainingToday == 0;

  /// 뜻과 발음이 이미 다 차 있는지. 채우기가 할 일이 없다(5차 525).
  ///
  /// 한때 하나라도 적혀 있으면 막게 했다가 되돌렸다(5차 557, 사용자 결정).
  /// 문장 쪽은 재료 둘이 결과 하나를 두고 다투지만, 단어는 재료가 낱말
  /// 하나뿐이고 뜻과 발음은 둘 다 결과다. huge의 발음은 뜻을 뭐라 적었든
  /// 휴지다. 어긋날 자리가 없으니 막을 까닭도 없다.
  ///
  /// 사전에서 뜻을 보고 손으로 적은 뒤 발음만 받는 길이 흔하다.
  ///
  /// _fillBasics는 둘 다 찼을 때 서버를 부르지 않고 돌아선다(한도를
  /// 아끼려는 것이라 맞다). 그런데 단추는 켜진 채였고 까닭은 시트 맨
  /// 아래에만 적혀서, 눌러도 아무 일이 없는 것처럼 보였다.
  bool get _basicsFilled =>
      _meaning.text.trim().isNotEmpty &&
      _pronunciation.text.trim().isNotEmpty;

  /// 예문 단추가 막힌 까닭. 단추 바로 아래 줄에 적는다.
  ///
  /// 전에는 _notice에만 적었는데 그 줄은 예문 칸을 다 지나 시트 맨 아래에
  /// 있어서, 단추를 눌러도 아무 일도 안 일어난 것처럼 보였다(5차 506).
  String? get _examplesBlocked {
    if (_examplesExhausted) return exampleQuotaExhaustedText;
    final cap = _assist.maxExamplesPerWord;
    if (cap == null) return null;
    final filled = [
      for (final c in _exampleTexts)
        if (c.text.trim().isNotEmpty) c,
    ].length;
    if (filled >= cap && _exampleTexts.length >= cap) {
      return exampleFillCapText(cap);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _exampleTexts.length; i++) {
      _watchExample(_exampleTexts[i], _exampleMeanings[i]);
    }
    // 손으로 적어 넣어도 단추가 제때 꺼지게 한다(5차 525).
    _word.addListener(_onBasicsChanged);
    _meaning.addListener(_onBasicsChanged);
    _pronunciation.addListener(_onBasicsChanged);
    _assist.refreshUsage().then((_) {
      if (mounted) {
        setState(() {
          _usageChecked = true;
          _usageLoading = false;
        });
      }
    }).catchError((_) {
      // 못 읽어도 단추는 쓸 수 있게 둔다. 서버가 막으면 그때 알린다.
      if (mounted) {
        setState(() {
          _usageChecked = false;
          _usageLoading = false;
        });
      }
    });
  }
  String? _notice;

  /// 지금 저장을 막는 까닭. 누르기 전에 보여 준다(5차 504).
  ///
  /// 빈 예문 칸은 그냥 버리지만, **뜻만 적어 둔 칸**은 버리면 적은 글이
  /// 말없이 사라진다.
  String? get _blocked {
    // 낱말을 비우면 무엇을 외우는지가 사라진다. 추가 시트도 같은 칸만 꼭
    // 받는다(별표가 붙은 칸).
    if (_word.text.trim().isEmpty) return '낱말을 적어 주세요.';
    final at = wordExampleMissingTextAt(
      [for (final c in _exampleTexts) c.text],
      [for (final c in _exampleMeanings) c.text],
    );
    return at == null ? null : wordExampleNeedsTextMessage(at);
  }

  /// 꼬리말 끝에 오늘 쓴 횟수를 잇는다(6차 반복 72).
  ///
  /// 추가 시트와 문장 고치기 창은 횟수를 머리에 띄워 주는데 **이 창만 안
  /// 보여 줬다.** 다 쓰고 나서야 '다 썼어요'를 보니, 그 전에 몇 번 남았는지
  /// 알 길이 없었다. 줄을 새로 더하지 않고 있는 꼬리말에 잇는다 - 시트가
  /// 한 줄 길어지면 작은 화면에서 아래 단추가 접히는 자리로 밀려난다
  /// (반복 71에서 겪었다).
  String _withUsage(String hint, {required int? used, required int? limit}) {
    final label = assistUsageLabel(used: used, limit: limit);
    return label == null ? hint : '$hint · $label';
  }

  /// 적는 대로 단추와 안내가 따라 바뀐다.
  void _watchExample(TextEditingController text, TextEditingController meaning) {
    text.addListener(_onExampleChanged);
    meaning.addListener(_onExampleChanged);
  }

  void _onExampleChanged() {
    if (mounted) setState(() {});
  }

  void _onBasicsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _word.removeListener(_onBasicsChanged);
    _meaning.removeListener(_onBasicsChanged);
    _pronunciation.removeListener(_onBasicsChanged);
    _word.dispose();
    _meaning.dispose();
    _pronunciation.dispose();
    _synonymInput.dispose();
    for (final c in [..._exampleTexts, ..._exampleMeanings]) {
      c.dispose();
    }
    super.dispose();
  }

  void _addSynonym() {
    final one = _synonymInput.text.trim();
    if (one.isEmpty) return;
    if (_synonyms.length >= synonymsMaxCount) {
      setState(() => _notice = '유의어는 $synonymsMaxCount개까지 넣을 수 있어요.');
      return;
    }
    if (_synonyms.any((s) => s.toLowerCase() == one.toLowerCase())) {
      setState(() => _notice = '이미 있는 유의어예요.');
      return;
    }
    setState(() {
      _synonyms = [..._synonyms, one];
      _synonymInput.clear();
      _notice = null;
    });
  }

  void _addExampleField() {
    if (_exampleTexts.length >= examplesMaxCount) {
      setState(() => _notice = '예문은 $examplesMaxCount개까지 넣을 수 있어요.');
      return;
    }
    setState(() {
      final text = TextEditingController();
      final meaning = TextEditingController();
      _watchExample(text, meaning);
      _exampleTexts.add(text);
      _exampleMeanings.add(meaning);
      _exampleSources.add('');
      _notice = null;
    });
  }

  void _removeExampleField(int index) {
    setState(() {
      _exampleTexts.removeAt(index).dispose();
      _exampleMeanings.removeAt(index).dispose();
      _exampleSources.removeAt(index);
      _notice = null;
    });
  }

  /// 뜻과 발음만 받아 빈 칸을 채운다(5차 472, 사용자 요청).
  ///
  /// 예문은 아래 '예문 채우기'가 맡는다. 둘은 쓰임이 다르다 - 뜻·발음은
  /// 한 번 채우면 끝이고 예문은 여러 개를 더 받는다.
  Future<void> _fillBasics() async {
    if (_filling || _saving) return;
    if (_meaning.text.trim().isNotEmpty &&
        _pronunciation.text.trim().isNotEmpty) {
      setState(() => _notice = '뜻과 발음을 이미 적어 두었어요.');
      return;
    }
    setState(() {
      _filling = true;
      _notice = null;
    });
    String? note;
    try {
      // count 0이면 서버가 예문을 만들지 않는다.
      final suggestion = await _assist.suggestWord(
        // 고른 언어와 적는 중인 낱말로 받는다(6차 반복 70·71). 언어를
        // 바로잡고 채우기를 누르면 그 언어의 뜻이 와야 한다.
        language: _language,
        // 적는 중인 낱말로 받는다(6차 반복 70). 오타를 고친 뒤 채우기를
        // 누르면, 저장 전이어도 고친 낱말의 뜻이 와야 한다.
        word: _word.text.trim(),
        count: 0,
      );
      if (!mounted) return;
      final meaning = suggestion.translation?.trim() ?? '';
      final sound = suggestion.pronunciation?.trim() ?? '';
      if (_meaning.text.trim().isEmpty && meaning.isNotEmpty) {
        _meaning.text = meaning;
      }
      if (_pronunciation.text.trim().isEmpty && sound.isNotEmpty) {
        _pronunciation.text = sound;
      }
      if (meaning.isEmpty && sound.isEmpty) {
        note = '받지 못했어요. 잠시 뒤 다시 해 주세요.';
      }
    } on SentenceAssistQuotaExceeded {
      note = assistQuotaExhaustedMessage;
    } on SentenceAssistUnavailable catch (e) {
      note = e.reason;
    } catch (_) {
      note = '받지 못했어요. 잠시 뒤 다시 해 주세요.';
    } finally {
      if (mounted) {
        setState(() {
          _filling = false;
          _notice = note;
        });
      }
    }
  }

  /// 예문만 받는다(5차 472, 사용자 요청).
  ///
  /// 아직 저장하지 않은 입력칸을 그대로 쓰고, 지금 칸의 예문을 겹치지
  /// 않게 서버로 함께 보낸다.
  Future<void> _fillExamples() async {
    if (_fillingExamples || _saving) return;
    // 상한을 모르면 묻기 전에 서버에 물어 온다. 모르는 채로 물으면 시트가
    // 틀린 상한을 적고, 서버가 깎을 개수를 고르게 된다(5차 507).
    if (_assist.maxExamplesPerWord == null) {
      setState(() => _fillingExamples = true);
      await _assist.refreshUsage();
      if (!mounted) return;
      setState(() => _fillingExamples = false);
    }
    if (_assist.examplesRemainingToday == 0) {
      // 까닭은 _examplesBlocked가 단추 바로 아래에 적는다. 여기서 _notice에도
      // 같은 문장을 넣으면 시트 맨 아래에 똑같은 말이 한 번 더 나온다.
      // 누르기 전에는 한도를 몰라 단추가 열려 있으므로, 눌러서 여기까지
      // 오는 길이 실제로 있다(5차 513).
      setState(() {});
      return;
    }
    final cap = _assist.maxExamplesPerWord ?? examplesMaxCount;
    final room = cap - _exampleTexts.length;
    final emptySlots = [
      for (final (index, c) in _exampleTexts.indexed)
        if (c.text.trim().isEmpty) index,
    ];
    if (room <= 0 && emptySlots.isEmpty) {
      // 까닭은 _examplesBlocked가 단추 바로 아래에 적는다. 시트 맨 아래
      // _notice에만 적으면 눌러도 아무 일 없는 것처럼 보인다(5차 506).
      setState(() {});
      return;
    }
    final count = await askExampleCount(
      context,
      room: emptySlots.length + room < 1 ? 1 : emptySlots.length + room,
      already: [
        for (final c in _exampleTexts)
          if (c.text.trim().isNotEmpty) c,
      ].length,
      maxPerWord: _assist.maxExamplesPerWord,
      remainingToday: _assist.examplesRemainingToday,
      exampleCredits: _assist.exampleCredits,
    );
    if (!mounted || count == null) return;

    setState(() {
      _fillingExamples = true;
      _notice = null;
    });
    String? note;
    try {
      final suggestion = await _assist.suggestWord(
        language: _language,
        word: _word.text.trim(),
        existingExamples: [
          for (final c in _exampleTexts)
            if (c.text.trim().isNotEmpty) c.text.trim(),
        ],
        count: count,
      );
      if (!mounted) return;
      var slot = 0;
      for (final example in suggestion.examples) {
        if (slot < emptySlots.length) {
          final at = emptySlots[slot];
          _exampleTexts[at].text = example.text;
          _exampleMeanings[at].text = example.translation;
        } else {
          if (_exampleTexts.length >= examplesMaxCount) break;
          _exampleTexts.add(TextEditingController(text: example.text));
          _exampleMeanings
              .add(TextEditingController(text: example.translation));
          _exampleSources.add('');
        }
        slot++;
      }
      if (suggestion.examples.isEmpty) {
        note = '예문을 받지 못했어요. 잠시 뒤 다시 해 주세요.';
      }
    } on SentenceAssistQuotaExceeded catch (e) {
      // 예문 한도와 뜻·발음 한도는 다른 축이다. 다 쓴 쪽을 적는다(5차 517).
      note =
          e.examples ? exampleQuotaExhaustedText : assistQuotaExhaustedMessage;
    } on SentenceAssistUnavailable catch (e) {
      note = e.reason;
    } catch (_) {
      note = '예문을 받지 못했어요. 잠시 뒤 다시 해 주세요.';
    } finally {
      if (mounted) {
        setState(() {
          _fillingExamples = false;
          _notice = note;
        });
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    // 비어 있는 예문 칸은 버린다. 칸만 열어 두고 저장해도 괜찮아야 한다.
    final examples = <WordExample>[
      for (final (index, c) in _exampleTexts.indexed)
        if (c.text.trim().isNotEmpty)
          WordExample(
            text: c.text.trim(),
            translation: _exampleMeanings[index].text.trim(),
            sourceSentenceId: _exampleSources[index],
          ),
    ];
    final result = await MyWordStore.saveEdits(
      widget.accountId,
      widget.word.id,
      word: _word.text,
      language: _language,
      meaning: _meaning.text,
      pronunciation: _pronunciation.text,
      synonyms: _synonyms,
      examples: examples,
    );
    if (!mounted) return;
    if (result != WordEditResult.saved) {
      setState(() {
        _saving = false;
        // 이미 있는 낱말은 다시 눌러도 안 된다. 저장 실패와 다른 말을 쓴다.
        _notice = result == WordEditResult.duplicate
            ? '이미 저장한 단어예요.'
            : saveFailedMessage;
      });
      return;
    }
    Navigator.of(context).pop(widget.word.copyWith(
      language: _language,
      word: _word.text.trim(),
      meaning: _meaning.text.trim(),
      pronunciation: _pronunciation.text.trim(),
      synonyms: _synonyms,
      examples: examples,
    ));
  }

  /// 예문 한 짝(원문 + 뜻)을 한 장에 담는다(5차 565). 추가 시트와 같은 꼴.
  Widget _exampleCard(int index) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
      decoration: BoxDecoration(
        color: context.tokens.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Text('${index + 1}',
                    style:
                        context.texts.labelSmall.copyWith(color: cs.primary)),
              ),
              const Spacer(),
              IconButton(
                key: ValueKey('edit-word-example-remove-$index'),
                tooltip: '이 예문 빼기',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () => _removeExampleField(index),
                icon: Icon(Icons.close_rounded,
                    size: 18, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            key: ValueKey('edit-word-example-$index'),
            controller: _exampleTexts[index],
            maxLength: exampleMaxLength,
            minLines: 1,
            maxLines: 3,
            buildCounter: nearLimitCounter,
            decoration: filledInputDecoration(context,
                label: wordExampleLabel, showCounter: true),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: ValueKey('edit-word-example-meaning-$index'),
            controller: _exampleMeanings[index],
            maxLength: exampleMaxLength,
            minLines: 1,
            maxLines: 3,
            buildCounter: nearLimitCounter,
            decoration: filledInputDecoration(context,
                label: wordExampleMeaningLabel, showCounter: true),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // 막힌 까닭이 있으면 그것부터 적는다. 꺼진 단추 바로 위다(5차 504).
    final blocked = _blocked;
    final notice = blocked ?? _notice;
    return SafeArea(
      top: false,
      // 가운데만 구르고 저장은 바닥에 붙어 있는다. 추가 시트와 같다(5차 565).
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text('단어 고치기', style: context.texts.titleLarge),
                  ),
                  // 어느 언어에 둘지. 보관함 필터 줄과 같은 고르개다
                  // (6차 반복 71). 언어를 바꾸면 낱말이 그 탭으로 옮겨
                  // 간다 - 복습 기록은 id에 묶여 있어 따라온다.
                  //
                  // 머리줄에 둔다. 본문에 한 줄을 더하면 시트가 길어져
                  // 작은 화면에서 아래 단추가 접히는 자리로 밀려난다.
                  LearningLanguagePicker(
                    key: const ValueKey('edit-word-language'),
                    value: _language,
                    compact: true,
                    onChanged: (next) => setState(() => _language = next),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SheetScrollBody(
                padding: const EdgeInsets.fromLTRB(
                    20, AppSpacing.lg, 20, AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 낱말 칸. 추가 시트와 같은 차례로 둔다 - 단어, 뜻,
                    // 발음(6차 반복 70). 길이도 추가 시트와 같게 80자다.
                    TextField(
                      key: const ValueKey('edit-word-word-input'),
                      controller: _word,
                      maxLength: wordMaxLength,
                      textInputAction: TextInputAction.next,
                      decoration:
                          filledInputDecoration(context, label: wordFieldLabel),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // 테두리를 없애고 면으로 그린다(5차 565, 사용자 요청).
                    // 안 적어도 되는 칸에는 꼬리말을 붙이지 않는다.
                    TextField(
                      key: const ValueKey('edit-word-meaning-input'),
                      controller: _meaning,
                      maxLength: meaningMaxLength,
                      decoration: filledInputDecoration(context,
                          label: wordMeaningLabel),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      key: const ValueKey('edit-word-pronunciation-input'),
                      controller: _pronunciation,
                      maxLength: meaningMaxLength,
                      decoration: filledInputDecoration(
                        context,
                        label: wordPronunciationLabel,
                        hint: '한글로 소리 나는 대로',
                      ),
                    ),
                    // 문장 추가와 같은 차례로 둔다(5차 556, 사용자 요청).
                    // 단어 - 뜻 - 발음 - 단추. 전에는 낱말 옆에 있었다(470).
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton.tonalIcon(
                      key: const ValueKey('edit-word-fill'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48)),
                      onPressed: _filling ||
                              _saving ||
                              _usageLoading ||
                              _exhausted ||
                              _basicsFilled
                          ? null
                          : _fillBasics,
                      icon: _filling
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const AssistIcon(AssistKind.meaning, size: 18),
                      label: const Text(wordFillBasicsLabel),
                    ),
                    // 무엇을 채우는지 적는다. 추가 시트와 같은 말이다(5차 472).
                    const SizedBox(height: AppSpacing.xs + 2),
                    Text(
                      assistFillHint(
                        loading: _usageLoading,
                        whenReady: _basicsFilled
                            ? wordFillBasicsDoneHint
                            : _exhausted
                                ? assistQuotaExhaustedMessage
                                // 다 썼거나 할 일이 없을 때는 붙이지 않는다.
                                // 그 두 말은 이미 사정을 적고 있고, 숫자가
                                // 필요한 때는 아직 남아 있을 때다.
                                : _withUsage(
                                    wordFillBasicsHint,
                                    used: _assistUsed,
                                    limit: _assist.dailyLimit,
                                  ),
                      ),
                      key: const ValueKey('edit-word-autofill-hint'),
                      style: context.texts.bodySmall
                          .copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(wordSynonymLabel, style: context.texts.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const ValueKey('edit-word-synonym-input'),
                            controller: _synonymInput,
                            onSubmitted: (_) => _addSynonym(),
                            decoration: filledInputDecoration(context,
                                label: '하나씩 적고 추가'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton(
                          key: const ValueKey('edit-word-synonym-add'),
                          onPressed: _addSynonym,
                          child: const Text('추가'),
                        ),
                      ],
                    ),
                    if (_synonyms.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final (index, one) in _synonyms.indexed)
                            InputChip(
                              key: ValueKey('edit-word-synonym-$index'),
                              label: Text(one),
                              onDeleted: () => setState(() =>
                                  _synonyms = [..._synonyms]..removeAt(index)),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    Text(wordExampleLabel, style: context.texts.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    for (final (index, _) in _exampleTexts.indexed)
                      _exampleCard(index),
                    // 예문 단추는 예문 칸 아래에 둔다. 추가 시트와 같은
                    // 자리다(5차 472·565).
                    Row(
                      children: [
                        if (_exampleTexts.length < examplesMaxCount)
                          TextButton.icon(
                            key: const ValueKey('edit-word-example-add'),
                            onPressed: _addExampleField,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('예문 더 넣기'),
                          ),
                        const Spacer(),
                        TextButton.icon(
                          key: const ValueKey('edit-word-fill-examples'),
                          onPressed: _fillingExamples ||
                                  _saving ||
                                  _usageLoading ||
                                  _examplesBlocked != null
                              ? null
                              : _fillExamples,
                          icon: _fillingExamples
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const AssistIcon(AssistKind.example, size: 18),
                          label: const Text(wordFillExamplesLabel),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      assistFillHint(
                        loading: _usageLoading,
                        whenReady: _examplesBlocked ??
                            _withUsage(
                              wordFillExamplesHint,
                              used: _examplesUsed,
                              limit: _assist.exampleDailyLimit,
                            ),
                      ),
                      key: const ValueKey('edit-word-examples-hint'),
                      style: context.texts.bodySmall
                          .copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                    top: BorderSide(color: context.tokens.dividerSubtle)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('edit-word-save'),
                        onPressed: _saving || blocked != null ? null : _save,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: Text(_saving ? '저장 중…' : '저장'),
                      ),
                    ),
                    if (notice != null) ...[
                      const SizedBox(height: AppSpacing.xs + 2),
                      Text(notice,
                          key: const ValueKey('edit-word-notice'),
                          textAlign: TextAlign.center,
                          style: context.texts.bodySmall
                              .copyWith(color: colors.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
