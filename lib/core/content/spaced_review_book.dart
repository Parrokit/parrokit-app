// 간격 반복 기록 한 권(사용자 요청 2026-12-02: "문장도 단어처럼 복습").
//
// 단어 복습(`WordReviewStore`)이 쓰던 기록 읽기·쓰기를 떼어 냈다. 간격 계산(SM-2)은
// 그대로 `WordReviewStore`의 함수들을 쓴다 - 문장과 단어가 **같은 규칙**으로 벌어진다.
// 권마다 키 앞머리와 '바뀌었다' 알림만 다르다.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:parrokit/core/content/word_review_store.dart';

class SpacedReviewBook {
  SpacedReviewBook({required this.keyPrefix, required this.revision});

  /// 기기 저장소 키의 앞머리. 뒤에 계정 id가 붙는다.
  final String keyPrefix;

  /// 기록이 바뀔 때마다 올린다. 목록·카드가 듣고 다시 센다.
  final ValueNotifier<int> revision;

  String keyFor(String accountId) => '$keyPrefix$accountId';

  Future<Map<String, WordReview>> loadAll(String accountId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyFor(accountId));
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is Map)
            entry.key as String: _fromJson(entry.value as Map),
      };
    } catch (_) {
      return {};
    }
  }

  static WordReview _fromJson(Map json) {
    DateTime? time(String key) => json[key] is int
        ? DateTime.fromMillisecondsSinceEpoch(json[key] as int)
        : null;
    // 칸이 생기기 전 기록에는 없다. 없거나 이상하면 0.
    int count(String key) =>
        json[key] is int && (json[key] as int) > 0 ? json[key] as int : 0;
    return WordReview(
      step: json['step'] is int ? json['step'] as int : 0,
      dueAt: time('dueAt'),
      lastReviewedAt: time('lastReviewedAt'),
      ease: (json['ease'] as num?)?.toDouble(),
      intervalDays: (json['intervalDays'] as num?)?.toInt(),
      againCount: count('againCount'),
      knownCount: count('knownCount'),
      easyCount: count('easyCount'),
    );
  }

  /// 복습 결과를 남긴다. 간격과 쉬움 계수를 함께 갱신한다.
  Future<WordReview> record(
    String accountId,
    String itemId, {
    required ReviewRating rating,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final all = await loadAll(accountId);
    final current = all[itemId] ?? const WordReview();
    final ease = WordReviewStore.nextEase(current.easeOrDefault, rating);
    final interval = WordReviewStore.nextInterval(
      interval: current.intervalOrFromStep,
      step: current.step,
      ease: ease,
      rating: rating,
    );
    final next = WordReview(
      // '다시'면 단계가 처음으로 돌아간다. 화면의 점도 비워진다.
      step: rating == ReviewRating.again ? 0 : current.step + 1,
      dueAt: rating == ReviewRating.again
          ? at
          : WordReviewStore.dueDayAfter(at, interval),
      lastReviewedAt: at,
      ease: ease,
      intervalDays: interval,
      againCount: current.againCount + (rating == ReviewRating.again ? 1 : 0),
      knownCount: current.knownCount + (rating == ReviewRating.known ? 1 : 0),
      easyCount: current.easyCount + (rating == ReviewRating.easy ? 1 : 0),
    );
    all[itemId] = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      keyFor(accountId),
      jsonEncode({
        for (final e in all.entries)
          e.key: {
            'step': e.value.step,
            if (e.value.ease != null) 'ease': e.value.ease,
            if (e.value.intervalDays != null)
              'intervalDays': e.value.intervalDays,
            if (e.value.dueAt != null)
              'dueAt': e.value.dueAt!.millisecondsSinceEpoch,
            if (e.value.lastReviewedAt != null)
              'lastReviewedAt': e.value.lastReviewedAt!.millisecondsSinceEpoch,
            if (e.value.againCount > 0) 'againCount': e.value.againCount,
            if (e.value.knownCount > 0) 'knownCount': e.value.knownCount,
            if (e.value.easyCount > 0) 'easyCount': e.value.easyCount,
          },
      }),
    );
    revision.value++;
    return next;
  }

  /// [now] 기준으로 복습할 것. 기한이 지난 것부터, 처음 보는 것은 뒤에.
  static List<T> dueOf<T>(
    List<T> items,
    String Function(T) idOf,
    Map<String, WordReview> reviews,
    DateTime now,
  ) {
    bool isDue(T item) {
      final due = reviews[idOf(item)]?.dueAt;
      return due == null || !due.isAfter(now);
    }

    final due = items.where(isDue).toList();
    due.sort((a, b) {
      final da = reviews[idOf(a)]?.dueAt, db = reviews[idOf(b)]?.dueAt;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return due;
  }
}
