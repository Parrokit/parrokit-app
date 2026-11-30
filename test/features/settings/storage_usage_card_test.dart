// 저장 용량 카드와 범례 알약이 **한 곳**에 있다(정리 잡 반복 107).
//
// 전에는 둘이 라이브러리 폴더 섹션과 설정의 원격 저장소 섹션에 있었다. 알약은
// 글자까지 같았고, 카드는 설정 쪽이 라이브러리 쪽에 action·breakdown만 더한
// 꼴이었다(이름만 description / subtitle로 달랐다). **두 화면이 같은 것을
// 보여 주므로 한쪽 모양만 다듬으면 바로 눈에 띈다.**
//
// 실행: flutter test test/features/settings/storage_usage_card_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/widgets/storage_usage_card.dart';

Future<void> pumpCard(WidgetTester tester, Widget card) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: card)),
    );

void main() {
  group('용량 카드', () {
    testWidgets('제목·용량·설명을 적는다', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => storageUsageCard(
              context,
              icon: Icons.phone_android_rounded,
              title: '이 기기 저장 용량',
              subtitle: '남아 있는 파일이에요.',
              usageText: '1.2GB',
              color: Colors.teal,
            ),
          ),
        ),
      ));

      expect(find.text('이 기기 저장 용량'), findsOneWidget);
      expect(find.text('1.2GB'), findsOneWidget);
      expect(find.text('남아 있는 파일이에요.'), findsOneWidget);
    });

    testWidgets('progress가 없으면 막대를 그리지 않는다', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => storageUsageCard(
              context,
              icon: Icons.cloud,
              title: '서버',
              subtitle: '설명',
              usageText: '0B',
              color: Colors.blue,
            ),
          ),
        ),
      ));
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    // 1을 넘는 값을 그대로 주면 Flutter가 터진다. 쓴 용량이 할당량을 넘는
    // 계정이 실제로 있다.
    testWidgets('progress를 0~1로 자른다', (tester) async {
      for (final pair in [(1.5, 1.0), (-0.5, 0.0), (0.25, 0.25)]) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => storageUsageCard(
                context,
                icon: Icons.cloud,
                title: '서버',
                subtitle: '설명',
                usageText: '0B',
                color: Colors.blue,
                progress: pair.$1,
              ),
            ),
          ),
        ));
        final bar = tester.widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator));
        expect(bar.value, pair.$2, reason: '${pair.$1}을 안 잘랐다');
      }
    });

    testWidgets('breakdown과 action은 준 것만 그린다', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => storageUsageCard(
              context,
              icon: Icons.cloud,
              title: '서버',
              subtitle: '설명',
              usageText: '0B',
              color: Colors.blue,
              breakdown: const [Text('조각')],
              action: TextButton(onPressed: () {}, child: const Text('바꾸기')),
            ),
          ),
        ),
      ));
      expect(find.text('조각'), findsOneWidget);
      expect(find.text('바꾸기'), findsOneWidget);
      expect(find.byType(Wrap), findsOneWidget);
    });
  });

  group('범례 알약', () {
    testWidgets('글을 적고 그 색을 옅게 깐다', (tester) async {
      await pumpCard(
        tester,
        Builder(
          builder: (context) => storageLegendChip(
            context,
            label: 'Parrokit 1.2GB',
            color: Colors.purple,
          ),
        ),
      );

      expect(find.text('Parrokit 1.2GB'), findsOneWidget);
      final box = tester.widget<Container>(find
          .ancestor(
              of: find.text('Parrokit 1.2GB'), matching: find.byType(Container))
          .first);
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.color, Colors.purple.withValues(alpha: 0.16));
    });
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적으면 목록 밖에 거리가 남아도 통과한다(반복 101).
    // lib 전체를 본다.
    test('카드와 알약을 그리는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) {
            final source = code(file.path);
            // 알약 쪽은 `range.color.withValues(...)`처럼 다른 색을 옅게
            // 까는 자리(자막 파형)와 섞이지 않게 **칸 이름까지** 본다.
            return source.contains('AlwaysStoppedAnimation<Color>(color)') ||
                source.contains('color: color.withValues(alpha: 0.16),');
          })
          .map((file) => file.path)
          .toList();
      expect(owners, ['lib/core/shared/widgets/storage_usage_card.dart']);
    });

    test('두 섹션이 공용 것을 부른다', () {
      for (final path in [
        'lib/features/collection/library/presentation/sections/library_folder_section.dart',
        'lib/features/settings/more/presentation/sections/remote_storage_section.dart',
      ]) {
        final source = code(path);
        expect(source, contains('storageUsageCard('), reason: path);
        expect(source, contains('storageLegendChip('), reason: path);
        // 제 몫을 다시 두면 안 된다.
        expect(source, isNot(contains('_buildUsageCard')), reason: path);
        expect(source, isNot(contains('_buildLegendChip')), reason: path);
      }
    });
  });
}
