// 클립의 폴더·제목·태그를 적는 칸(정리 잡 반복 380).
//
// 클립을 만들거나 고칠 때 **어느 폴더에 넣을지**를 여기서 정한다
// (`metadata_inputs_section` 246줄, 화면 테스트 없음 — 있던 것은 태그 로직과
// 소스 글자만 본다). 틀리면 조용하다:
// - 고르기 창을 그냥 닫았는데 폴더가 비워진다
// - 고른 폴더가 아니라 다른 폴더로 들어간다
// - 태그를 지웠는데 옆 태그가 지워진다
//
// 태그 로직은 진짜(`EditTagMixin`)를 쓰고 나머지 Provider는 비워 둔다.
//
// 실행: flutter test test/features/content_studio/metadata_inputs_section_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/features/content-studio/captioning/data/constants/edit_strings.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/providers/captioning_provider.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/providers/mixins/edit_tag_mixin.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/sections/metadata_inputs_section.dart';

class _Vm extends ChangeNotifier
    with EditTagMixin
    implements CaptioningProvider {
  @override
  final titleCtl = TextEditingController();
  @override
  final collectionNameCtl = TextEditingController();
  @override
  final tagsCtl = TextEditingController();

  @override
  List<String> allCollectionNames = ['여행', '여행/일본', '드라마'];

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

void main() {
  late _Vm vm;

  setUp(() => vm = _Vm());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => MetadataInputsSection(vm: vm),
          ),
        ),
      ),
    ));
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  Future<void> openPicker(WidgetTester tester) =>
      tapKey(tester, 'caption-folder-field');

  /// 그 이름표가 붙은 줄의 입력칸.
  Finder fieldOf(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
      matching: find.byType(TextField));

  group('폴더', () {
    testWidgets('아직 안 골랐으면 고르라고 적는다', (tester) async {
      await open(tester);

      expect(find.text(EditStrings.collectionLabel), findsOneWidget);
      expect(find.text(EditStrings.collectionHint), findsOneWidget);
    });

    testWidgets('고른 길은 단계로 풀어 보여 준다', (tester) async {
      vm.collectionNameCtl.text = ' 여행 / 일본 ';
      await open(tester);

      expect(find.text('여행 › 일본'), findsOneWidget);
      expect(find.text(EditStrings.collectionHint), findsNothing);
    });

    testWidgets('누르면 있는 폴더가 뜨고 지금 고른 것에 표시가 있다', (tester) async {
      vm.collectionNameCtl.text = '여행/일본';
      await open(tester);
      await openPicker(tester);

      expect(find.text('폴더 고르기'), findsOneWidget);
      for (final path in ['여행', '여행/일본', '드라마']) {
        expect(find.byKey(ValueKey('pick-folder-$path')), findsOneWidget);
      }
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('pick-folder-여행/일본')),
              matching: find.byIcon(Icons.check_rounded)),
          findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('아직 안 골랐으면 표시가 없다', (tester) async {
      await open(tester);
      await openPicker(tester);

      expect(find.byKey(const ValueKey('pick-folder-여행')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });

    testWidgets('폴더를 누르면 그 길이 들어가고 창이 닫힌다', (tester) async {
      vm.collectionNameCtl.text = '드라마';
      await open(tester);
      await openPicker(tester);
      await tapKey(tester, 'pick-folder-여행/일본');

      expect(vm.collectionNameCtl.text, '여행/일본');
      expect(find.text('폴더 고르기'), findsNothing);
      expect(find.text('여행 › 일본'), findsOneWidget);
    });

    testWidgets('안 고르고 닫으면 골라 둔 폴더가 그대로다', (tester) async {
      vm.collectionNameCtl.text = '드라마';
      await open(tester);
      await openPicker(tester);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.text('폴더 고르기'), findsNothing);
      expect(vm.collectionNameCtl.text, '드라마');
      expect(find.text('드라마'), findsOneWidget);
    });

    testWidgets('폴더 안에 새 폴더를 만들면 그 아래 길이 들어간다', (tester) async {
      await open(tester);
      await openPicker(tester);
      await tapKey(tester, 'new-folder-in-여행');
      await tester.enterText(
          find.byKey(const ValueKey('new-folder-name')), '유럽');
      await tapKey(tester, 'confirm-new-folder');

      expect(vm.collectionNameCtl.text, '여행/유럽');
      expect(find.text('여행 › 유럽'), findsOneWidget);
    });

    testWidgets('맨 위에 새 폴더를 만들면 그 이름이 들어간다', (tester) async {
      vm.collectionNameCtl.text = '드라마';
      await open(tester);
      await openPicker(tester);
      await tapKey(tester, 'new-root-folder');
      await tester.enterText(
          find.byKey(const ValueKey('new-folder-name')), '강의');
      await tapKey(tester, 'confirm-new-folder');

      expect(vm.collectionNameCtl.text, '강의');
    });
  });

  testWidgets('제목 칸에 적은 글이 제목으로 들어간다', (tester) async {
    await open(tester);
    await tester.enterText(fieldOf(EditStrings.clipTitleLabel), '도쿄 타워');

    expect(vm.titleCtl.text, '도쿄 타워');
    expect(vm.tagsCtl.text, isEmpty);
    expect(find.text(EditStrings.clipTitleHint), findsOneWidget);
  });

  group('태그', () {
    TextButton addButton(WidgetTester tester) => tester
        .widget<TextButton>(find.byKey(const ValueKey('caption-add-tag')));

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(fieldOf(EditStrings.tagsLabel), text);
      await tester.pump();
    }

    testWidgets('칸이 비었거나 빈칸뿐이면 추가가 꺼져 있고, 적으면 켜진다', (tester) async {
      await open(tester);
      expect(addButton(tester).onPressed, isNull);
      expect(find.byType(Chip), findsNothing);

      await type(tester, '   ');
      expect(addButton(tester).onPressed, isNull);

      await type(tester, '풍경');
      expect(addButton(tester).onPressed, isNotNull);
    });

    testWidgets('추가를 누르면 태그가 붙고 칸이 비워진다', (tester) async {
      await open(tester);
      await type(tester, ' 풍경 ');
      await tapKey(tester, 'caption-add-tag');

      expect(vm.tags, ['풍경']);
      expect(find.widgetWithText(Chip, '풍경'), findsOneWidget);
      expect(vm.tagsCtl.text, isEmpty);
      expect(vm.titleCtl.text, isEmpty);
    });

    testWidgets('자판의 완료로도 붙는다', (tester) async {
      await open(tester);
      await type(tester, '야경');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(vm.tags, ['야경']);
      expect(vm.tagsCtl.text, isEmpty);
    });

    testWidgets('이미 넣은 태그는 다시 붙이지 않고 알린다', (tester) async {
      vm.addTag('풍경');
      await open(tester);
      await type(tester, '풍경');
      await tapKey(tester, 'caption-add-tag');

      expect(vm.tags, ['풍경']);
      expect(find.text(EditStrings.duplicateTagMessage), findsOneWidget);
      expect(vm.tagsCtl.text, isEmpty);
    });

    testWidgets('새 태그를 붙일 때는 겹쳤다고 하지 않는다', (tester) async {
      vm.addTag('풍경');
      await open(tester);
      await type(tester, '야경');
      await tapKey(tester, 'caption-add-tag');

      expect(vm.tags, ['풍경', '야경']);
      expect(find.text(EditStrings.duplicateTagMessage), findsNothing);
    });

    testWidgets('태그의 x를 누르면 그 태그만 지운다', (tester) async {
      for (final tag in ['풍경', '야경', '성']) {
        vm.addTag(tag);
      }
      await open(tester);
      expect(find.byType(Chip), findsNWidgets(3));

      await tester.tap(find.descendant(
          of: find.widgetWithText(Chip, '야경'),
          matching: find.byIcon(Icons.close_rounded)));
      await tester.pumpAndSettle();

      expect(vm.tags, ['풍경', '성']);
      expect(find.widgetWithText(Chip, '야경'), findsNothing);
    });
  });
}
