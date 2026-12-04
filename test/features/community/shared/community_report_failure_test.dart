// 신고가 안 될 때(정리 잡 반복 534).
//
// 사유 고르기·남기기·취소·가짜 글은 `community_report_test`가 본다. 남은 것:
// - 로그인하지 않았으면 남기지 않고 로그인하라고 한다
// - 남기다 실패하면 '접수되었어요'라고 하지 않고 다시 하라고 한다 - 접수됐다고
//   하면 신고한 사람은 운영자가 볼 줄 알고 기다린다
//
// 실행: flutter test test/features/community/shared/community_report_failure_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/shared/data/community_report_repository.dart';
import 'package:parrokit/features/community/shared/presentation/community_error_text.dart';
import 'package:parrokit/features/community/shared/presentation/widgets/community_report_actions.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  _User(this.currentUser);
  @override
  final AppUser? currentUser;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reports extends CommunityReportRepository {
  _Reports() : super(firestore: FakeFirebaseFirestore());
  bool fails = false;
  int submits = 0;

  @override
  Future<void> submit({
    required String reporterId,
    required String postId,
    String? commentId,
    required String targetAuthorId,
    required ReportReason reason,
  }) async {
    submits++;
    if (fails) throw Exception('network');
  }
}

void main() {
  late _Reports reports;
  setUp(() => reports = _Reports());

  Future<void> report(WidgetTester tester, AppUser? user) async {
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(user),
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => buildCommunityReportAction(
                context: context,
                postId: 'p1',
                targetAuthorId: 'bob',
                repository: reports,
              ).onTap(),
              child: const Text('신고 누르기'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('신고 누르기'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report-reason-spam')));
    await tester.pumpAndSettle();
  }

  testWidgets('로그인하지 않았으면 남기지 않고 로그인하라고 한다', (tester) async {
    await report(tester, null);
    expect(reports.submits, 0);
    expect(find.text(communityLoginRequiredText), findsOneWidget);
    expect(find.textContaining('접수되었어요'), findsNothing);
  });

  testWidgets('빈 id도 로그인하지 않은 것으로 본다', (tester) async {
    await report(tester, const AppUser(id: ''));
    expect(reports.submits, 0);
    expect(find.text(communityLoginRequiredText), findsOneWidget);
  });

  testWidgets('남기다 실패하면 접수됐다고 하지 않고 다시 하라고 한다', (tester) async {
    reports.fails = true;
    await report(tester, const AppUser(id: 'alice'));
    expect(reports.submits, 1);
    expect(find.text('신고하지 못했어요. 잠시 뒤 다시 시도해 주세요.'), findsOneWidget);
    expect(find.textContaining('접수되었어요'), findsNothing);
  });
}
