import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'word_test_sheet.dart';

/// 단어 시험지를 A4 PDF로 그린다(2026-12-09, 사용자 요청).
///
/// 무엇을 넣을지는 `word_test_sheet.dart`가 정하고, 여기는 그리기만 한다.

/// 시험지에 쓰는 글꼴.
///
/// 앱 글꼴(IBM Plex Sans KR)은 한글·영어만 있고 일본어 가나·한자와 악센트
/// 붙은 라틴 문자가 없다. 그런 글자가 있을 때만 Noto 글꼴을 내려받아
/// [fallback]에 넣는다.
class WordTestFonts {
  const WordTestFonts({
    required this.regular,
    required this.bold,
    this.fallback = const [],
  });

  final pw.Font regular;
  final pw.Font bold;
  final List<pw.Font> fallback;
}

/// 내려받을 글꼴을 받지 못했을 때. 화면이 인터넷 연결을 확인하라고 알린다.
class WordTestFontException implements Exception {
  const WordTestFontException(this.font);
  final WordTestExtraFont font;

  @override
  String toString() => 'WordTestFontException($font)';
}

const _plexRegular = 'assets/fonts/IBMPlexSansKR/IBMPlexSansKR-Regular.ttf';
const _plexBold = 'assets/fonts/IBMPlexSansKR/IBMPlexSansKR-Bold.ttf';

/// [texts]를 그릴 글꼴을 준비한다. 앱 글꼴에 없는 글자가 있으면 그 글꼴을
/// 내려받는다(한 번 받으면 기기에 남겨 두고 다시 받지 않는다).
Future<WordTestFonts> loadWordTestFonts(
  Iterable<String> texts, {
  required String language,
}) async {
  final regularData = await rootBundle.load(_plexRegular);
  final boldData = await rootBundle.load(_plexBold);
  final glyphs =
      TtfParser(regularData).charToGlyphIndexMap.keys.toSet();
  final extras = wordTestExtraFonts(texts,
      hasGlyph: glyphs.contains, language: language);
  await _WordTestFontCache.install();
  final fallback = <pw.Font>[];
  // 순서를 고정한다: 언어 글꼴이 먼저, 라틴은 뒤.
  for (final extra in WordTestExtraFont.values) {
    if (!extras.contains(extra)) continue;
    final font = await switch (extra) {
      WordTestExtraFont.japanese => PdfGoogleFonts.notoSansJPRegular(),
      WordTestExtraFont.chinese => PdfGoogleFonts.notoSansSCRegular(),
      WordTestExtraFont.latin => PdfGoogleFonts.notoSansRegular(),
    };
    // printing은 받지 못하면 말없이 Helvetica를 돌려준다. 그대로 그리면
    // 글자가 빈 네모로 나와서, 시험지를 만들지 않고 알린다.
    if (font is! pw.TtfFont) throw WordTestFontException(extra);
    fallback.add(font);
  }
  return WordTestFonts(
    regular: pw.TtfFont(regularData),
    bold: pw.TtfFont(boldData),
    fallback: fallback,
  );
}

/// 내려받은 글꼴을 앱 지원 폴더에 두는 캐시.
///
/// printing의 기본 캐시는 메모리라 앱을 다시 켜면 몇 MB짜리 글꼴을 또 받는다.
/// [PdfGoogleFonts]는 캐시를 받는 자리가 없어 기본 캐시를 이것으로 바꾼다
/// (printing은 시험지에서만 쓴다).
class _WordTestFontCache extends PdfBaseCache {
  _WordTestFontCache(this.dir);

  final Directory dir;

  static Future<void> install() async {
    if (PdfBaseCache.defaultCache is _WordTestFontCache) return;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/pdf_fonts');
    if (!await dir.exists()) await dir.create(recursive: true);
    PdfBaseCache.defaultCache = _WordTestFontCache(dir);
  }

  File _file(String key) =>
      File('${dir.path}/${key.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_')}.ttf');

  @override
  Future<void> add(String key, Uint8List bytes) async {
    final file = _file(key);
    // 다 쓴 뒤에 이름을 바꾼다. 쓰다 끊긴 파일을 다음에 글꼴로 읽지 않게.
    final temp = File('${file.path}.part');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
  }

  @override
  Future<Uint8List?> get(String key) async {
    final file = _file(key);
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<bool> contains(String key) => _file(key).exists();

  @override
  Future<void> remove(String key) async {
    final file = _file(key);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> clear() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

const _ink = PdfColor.fromInt(0xFF1F2328);
const _muted = PdfColor.fromInt(0xFF6E7781);
const _rule = PdfColor.fromInt(0xFFB8BEC6);

/// 시험지 PDF를 만든다. 문제 페이지 뒤에 [includeAnswerKey]면 정답 페이지를
/// 붙인다.
Future<Uint8List> buildWordTestPdf({
  required List<WordTestQuestion> questions,
  required String language,
  required DateTime now,
  required WordTestFonts fonts,
  bool includeAnswerKey = true,
}) {
  final theme = pw.ThemeData.withFont(
    base: fonts.regular,
    bold: fonts.bold,
    fontFallback: fonts.fallback,
  );
  final doc = pw.Document(
    theme: theme,
    title: wordTestTitle(language),
    creator: 'Parrokit',
  );
  final questionPages = paginateWordTest(questions, wordTestQuestionsPerPage);
  final answerPages = includeAnswerKey
      ? paginateWordTest(questions, wordTestAnswersPerPage)
      : <List<WordTestQuestion>>[];
  final total = questionPages.length + answerPages.length;
  var pageNumber = 0;

  for (final page in questionPages) {
    pageNumber++;
    final current = pageNumber;
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 28),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _header(
            title: wordTestTitle(language),
            subtitle: wordTestSubtitle(questions),
            date: wordTestDateText(now),
            scoreTotal: questions.length,
          ),
          pw.SizedBox(height: 10),
          pw.Expanded(
            child: _columns(page, wordTestRowsPerColumn, _questionRow),
          ),
          _footer(current, total),
        ],
      ),
    ));
  }

  for (final page in answerPages) {
    pageNumber++;
    final current = pageNumber;
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 28),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _answerHeader(wordTestTitle(language), wordTestDateText(now)),
          pw.SizedBox(height: 10),
          pw.Expanded(
            child: _columns(page, wordTestAnswerRowsPerColumn, _answerRow),
          ),
          _footer(current, total),
        ],
      ),
    ));
  }

  return doc.save();
}

pw.Widget _header({
  required String title,
  required String subtitle,
  required String date,
  required int scoreTotal,
}) {
  pw.Widget blank(double width) => pw.Container(
        width: width,
        height: 16,
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _ink, width: 0.7)),
        ),
      );
  const label = pw.TextStyle(fontSize: 10, color: _ink);
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(title,
              style: pw.TextStyle(
                  fontSize: 20, fontWeight: pw.FontWeight.bold, color: _ink)),
          pw.Spacer(),
          pw.Text(date, style: const pw.TextStyle(fontSize: 10, color: _muted)),
        ],
      ),
      pw.SizedBox(height: 4),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Text(subtitle,
                style: const pw.TextStyle(fontSize: 10, color: _muted)),
          ),
          pw.Text('이름 ', style: label),
          blank(110),
          pw.SizedBox(width: 16),
          pw.Text('점수 ', style: label),
          blank(40),
          pw.Text(' / $scoreTotal', style: label),
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Container(height: 1.2, color: _ink),
    ],
  );
}

pw.Widget _answerHeader(String title, String date) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('정답',
                style: pw.TextStyle(
                    fontSize: 20, fontWeight: pw.FontWeight.bold, color: _ink)),
            pw.SizedBox(width: 10),
            pw.Text(title,
                style: const pw.TextStyle(fontSize: 11, color: _muted)),
            pw.Spacer(),
            pw.Text(date,
                style: const pw.TextStyle(fontSize: 10, color: _muted)),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(height: 1.2, color: _ink),
      ],
    );

/// 두 단. 문제가 적어도 칸 수는 그대로 두어 줄 간격이 페이지마다 같다.
pw.Widget _columns(
  List<WordTestQuestion> page,
  int rowsPerColumn,
  pw.Widget Function(WordTestQuestion) row,
) {
  final (left, right) = splitWordTestColumns(page, rowsPerColumn);
  pw.Widget column(List<WordTestQuestion> items) => pw.Column(
        children: [
          for (var i = 0; i < rowsPerColumn; i++)
            pw.Expanded(
              child: i < items.length ? row(items[i]) : pw.SizedBox(),
            ),
        ],
      );
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Expanded(child: column(left)),
      pw.SizedBox(width: 20),
      pw.Expanded(child: column(right)),
    ],
  );
}

pw.Widget _number(int number) => pw.SizedBox(
      width: 22,
      child: pw.Text('$number.',
          style: const pw.TextStyle(fontSize: 9, color: _muted)),
    );

pw.Widget _questionRow(WordTestQuestion q) => pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        _number(q.number),
        // 뜻은 길어서 칸을 넓게, 단어는 짧아서 답 칸을 넓게 준다.
        pw.SizedBox(
          width: q.asksMeaning ? 86 : 128,
          child: pw.Text(q.prompt,
              maxLines: 2,
              style: pw.TextStyle(
                  fontSize: q.asksMeaning ? 12 : 10.5,
                  fontWeight:
                      q.asksMeaning ? pw.FontWeight.bold : pw.FontWeight.normal,
                  color: _ink)),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(
          child: pw.Container(
            height: 20,
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.7)),
            ),
          ),
        ),
      ],
    );

pw.Widget _answerRow(WordTestQuestion q) => pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        _number(q.number),
        pw.SizedBox(
          width: 84,
          child: pw.Text(q.word,
              maxLines: 2,
              style: pw.TextStyle(
                  fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink)),
        ),
        pw.SizedBox(width: 6),
        pw.Expanded(
          child: pw.Text(q.meaning,
              maxLines: 2,
              style: const pw.TextStyle(fontSize: 9.5, color: _ink)),
        ),
      ],
    );

pw.Widget _footer(int page, int total) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(
        children: [
          pw.Text('Parrokit',
              style: const pw.TextStyle(fontSize: 8, color: _muted)),
          pw.Spacer(),
          pw.Text('$page / $total',
              style: const pw.TextStyle(fontSize: 8, color: _muted)),
        ],
      ),
    );
