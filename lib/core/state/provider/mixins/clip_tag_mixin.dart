// ============================================================================
// lib/core/state/provider/mixins/clip_tag_mixin.dart
// ============================================================================
//
// [역할]
// 클립 태그 스트리밍 및 캐싱 로직 분리 (Mixin)
//
// [레이어]
// Core > State > Provider > Mixins
// ============================================================================

import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import '../../../../../data/local/app_database.dart';

/// 이름이 같은 태그는 먼저 나온 하나만 남기고 이름 차례로 줄 세운다.
///
/// 두 갈래(모든 태그·쓰는 태그만)에 같은 여덟 줄이 글자까지 같게 있었다
/// (정리 잡 반복 263). 한쪽만 고치면 태그 목록 차례가 갈린다.
@visibleForTesting
List<Tag> distinctTagsByName(Iterable<Tag> tags) {
  final map = <String, Tag>{};
  for (final t in tags) {
    map.putIfAbsent(t.name, () => t);
  }
  return map.values.toList()..sort((a, b) => a.name.compareTo(b.name));
}

mixin ClipTagMixin on ChangeNotifier {
  AppDatabase get db;

  /// 전체 태그.
  List<Tag> _distinctTags = [];
  StreamSubscription<List<Tag>>? _tagSub;

  List<Tag> get distinctTags => _distinctTags;

  // ─────────────────────────────────────────────────────────────────
  // Methods
  // ─────────────────────────────────────────────────────────────────

  /// DB에 있는 태그를 중복 제거하여 저장, 구독하여 갱신.
  Stream<List<Tag>> _distinctTagsStream({bool onlyUsed = false}) {
    if (onlyUsed) {
      final jt = db.clipTags;
      final q = db.select(db.tags).join([
        innerJoin(jt, jt.tagId.equalsExp(db.tags.id)),
      ]);

      return q.watch().map(
          (rows) => distinctTagsByName(rows.map((r) => r.readTable(db.tags))));
    } else {
      return (db.select(db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map(distinctTagsByName);
    }
  }

  void startWatchingDistinctTags({bool onlyUsed = false}) {
    _tagSub?.cancel();
    _tagSub = _distinctTagsStream(onlyUsed: onlyUsed).listen((list) {
      _distinctTags = list;
      notifyListeners();
    });
  }

  void stopWatchingDistinctTags() {
    _tagSub?.cancel();
    _tagSub = null;
  }
}
