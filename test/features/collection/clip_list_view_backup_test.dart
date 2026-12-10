// 보관함 클립 줄의 '백업'(정리 잡 반복 490).
//
// 줄을 밀어 '백업'을 누르면 구독자면 서버로 옮기고 목록을 다시 읽고 알린다.
// 이미 서버에 있으면 알려만 주고, 구독 중이 아니면 까닭과 구독 길을 알린다.
// 백업 규칙(`clip_backup_action_test`)은 묶여 있지만 이 줄에서 그것을 잇는
// `_backUpClip`은 한 줄도 안 돌았다.
//
// 실행: flutter test test/features/collection/clip_list_view_backup_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/data/models/clip_item.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/clip_backup_action.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/clip_list_view.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/swipe_action_tile.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

ClipItem _item(int id, String title, String mode) => ClipItem(
      clip: Clip(
        id: id,
        title: title,
        filePath: 'clips/$id.mp4',
        ownerScope: 'device',
        storageMode: mode,
        storageBytes: 0,
        durationMs: 6000,
      ),
      tags: const [],
      segments: const [],
    );

class _Clips extends ChangeNotifier implements ClipProvider {
  final calls = <String>[];
  bool moveSucceeds = true;

  @override
  int? selectedCollectionId = 4;

  @override
  Future<bool> moveClipToServer(int clipId) async {
    calls.add('move $clipId');
    return moveSucceeds;
  }

  @override
  Future<void> selectCollection(int? collectionId) async =>
      calls.add('select $collectionId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sub extends ChangeNotifier implements SubscriptionProvider {
  _Sub(this.tier);
  @override
  SubscriptionTier tier;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tags extends ChangeNotifier implements TagFilterProvider {
  @override
  int get resultsVersion => 0;
  @override
  bool get isLoading => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Clips clips;

  setUp(() => clips = _Clips());

  Future<void> pump(WidgetTester tester, ClipItem item,
      {SubscriptionTier tier = SubscriptionTier.plus}) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clips),
        ChangeNotifierProvider<TagFilterProvider>.value(value: _Tags()),
        ChangeNotifierProvider<SubscriptionProvider>.value(value: _Sub(tier)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(body: ClipListView(items: [item], onOpen: (_) {})),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> swipeBackup(WidgetTester tester, String title) async {
    await tester.drag(
        find.descendant(
            of: find.byType(SwipeActionTile), matching: find.text(title)),
        const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('백업'));
    await tester.pumpAndSettle();
  }

  testWidgets('구독 중이면 서버로 옮기고, 보던 폴더를 다시 읽고, 백업했다고 알린다', (tester) async {
    await pump(
        tester, _item(7, '도쿄 타워', ClipStorageConstants.storageModeLocal));
    await swipeBackup(tester, '도쿄 타워');
    expect(clips.calls, ['move 7', 'select 4']);
    expect(find.text(backupDoneMessage(1)), findsOneWidget);
  });

  testWidgets('이미 서버에 있으면 옮기지 않고 알려만 준다', (tester) async {
    await pump(
        tester, _item(7, '도쿄 타워', ClipStorageConstants.storageModeServer));
    await swipeBackup(tester, '도쿄 타워');
    expect(clips.calls, isEmpty);
    expect(find.text(backupAlreadyDoneMessage), findsOneWidget);
  });

  testWidgets('구독 중이 아니면 옮기지 않고 까닭과 구독 길을 알린다', (tester) async {
    await pump(tester, _item(7, '도쿄 타워', ClipStorageConstants.storageModeLocal),
        tier: SubscriptionTier.free);
    await swipeBackup(tester, '도쿄 타워');
    expect(clips.calls, isEmpty);
    expect(find.text(backupNeedsSubscriptionMessage), findsOneWidget);
    expect(find.text('구독 보기'), findsOneWidget);
  });

  testWidgets('옮기지 못하면 목록을 다시 읽지도, 백업했다고 하지도 않는다', (tester) async {
    clips.moveSucceeds = false;
    await pump(
        tester, _item(7, '도쿄 타워', ClipStorageConstants.storageModeLocal));
    await swipeBackup(tester, '도쿄 타워');
    expect(clips.calls, ['move 7']);
    expect(find.text(backupDoneMessage(1)), findsNothing);
  });
}
