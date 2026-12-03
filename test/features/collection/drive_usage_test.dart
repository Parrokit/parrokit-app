// Google Drive 사용량을 막대와 범례에 쓸 몫으로 나누는 셈은 한 곳이다
// (정리 잡 반복 337).
//
// 더보기의 저장 용량과 보관함 폴더 화면이 같은 셈(다른 파일 = Drive 전체 -
// Parrokit, 남은 공간 = 한도 - Drive 전체)과 같은 조각 목록을 따로 적고
// 있었다. 한쪽만 고치면 같은 Drive를 두 화면이 다른 숫자로 보여 준다.
//
// 실행: flutter test test/features/collection/drive_usage_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/shared/storage_segment_bar.dart';

void main() {
  const gb = 1024 * 1024 * 1024;

  group('몫 나누기', () {
    test('다른 파일은 Drive 전체에서 Parrokit을 뺀 것, 남은 공간은 한도에서 Drive 전체를 뺀 것', () {
      const usage = DriveUsage(
          driveUsedBytes: 10 * gb,
          parrokitUsedBytes: 3 * gb,
          quotaBytes: 15 * gb);
      expect(usage.hasQuota, isTrue);
      expect(usage.otherBytes, 7 * gb);
      expect(usage.remainingBytes, 5 * gb);
    });

    // Drive 사용량과 우리가 센 크기는 다른 때에 읽는다. 잠깐 어긋나도 음수가
    // 화면에 나가면 안 된다("기타 파일 -12 MB").
    test('숫자가 어긋나도 0 아래로 가지 않는다', () {
      const usage = DriveUsage(
          driveUsedBytes: 2 * gb,
          parrokitUsedBytes: 3 * gb,
          quotaBytes: 1 * gb);
      expect(usage.otherBytes, 0);
      expect(usage.remainingBytes, 0);
    });

    test('한도를 모르면(없음·0·음수) 남은 공간은 0이다', () {
      for (final quota in <int?>[null, 0, -1]) {
        final usage = DriveUsage(
            driveUsedBytes: 10 * gb,
            parrokitUsedBytes: 3 * gb,
            quotaBytes: quota);
        expect(usage.hasQuota, isFalse, reason: '$quota');
        expect(usage.remainingBytes, 0, reason: '$quota');
        expect(usage.otherBytes, 7 * gb, reason: '$quota');
      }
    });
  });

  group('막대 조각', () {
    const colors = ColorScheme.light();

    test('한도를 알면 다른 파일·Parrokit·남은 공간 차례로 셋', () {
      final segments = const DriveUsage(
              driveUsedBytes: 10 * gb,
              parrokitUsedBytes: 3 * gb,
              quotaBytes: 15 * gb)
          .segments(colors);
      expect(segments.map((s) => s.value), [7 * gb, 3 * gb, 5 * gb]);
      expect(segments.map((s) => s.color), [
        colors.surfaceContainerHigh,
        colors.primary,
        colors.surfaceContainerHighest,
      ]);
    });

    // 한도를 모르는데 '남은 공간' 칸을 두면 0짜리 칸이 범례 없이 들어간다.
    test('한도를 모르면 다른 파일·Parrokit 둘뿐이다', () {
      final segments = const DriveUsage(
              driveUsedBytes: 10 * gb,
              parrokitUsedBytes: 3 * gb,
              quotaBytes: null)
          .segments(colors);
      expect(segments.map((s) => s.value), [7 * gb, 3 * gb]);
      expect(segments.map((s) => s.color),
          [colors.surfaceContainerHigh, colors.primary]);
    });
  });

  test('두 화면이 이 셈을 쓰고, 손으로 나누는 곳은 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n')
        .replaceAll(RegExp(r'\s+'), ' ');

    final settings = code(
        'lib/features/settings/more/presentation/sections/remote_storage_section.dart');
    final library = code(
        'lib/features/collection/library/presentation/sections/library_folder_section.dart');

    // 어느 숫자가 어느 자리인지까지 본다(Drive 전체와 Parrokit을 바꿔 넣으면
    // 막대가 뒤집힌다).
    expect(
        settings,
        contains('DriveUsage( driveUsedBytes: driveUsed, '
            'parrokitUsedBytes: parrokitUsed, quotaBytes: cloudQuota, )'));
    expect(
        library,
        contains('DriveUsage( driveUsedBytes: used, '
            'parrokitUsedBytes: parrokitUsed, quotaBytes: quota, )'));
    for (final screen in [settings, library]) {
      expect(screen, contains('final otherUsed = usage.otherBytes;'));
      expect(screen, contains('final remaining = usage.remainingBytes;'));
      expect(screen, contains('final segments = usage.segments(cs);'));
      expect(screen, isNot(contains('<StorageSegment>[')));
      expect(screen, isNot(contains('math.max(')));
    }
  });
}
