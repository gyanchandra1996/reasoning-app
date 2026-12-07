import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';

class ExcelImportParseResult {
  final List<ReasoningQuestion> questions;
  final List<String> warnings;
  final int totalRowsRead;

  const ExcelImportParseResult({
    required this.questions,
    required this.warnings,
    required this.totalRowsRead,
  });
}

/// Pure-Dart Master Excel (.xlsx) & CSV Importer + Template Generator.
/// Avoids third-party Excel package conflicts while supporting standard Excel workbooks.
class MasterExcelService {
  static const List<String> headers = [
    'Question ID',
    'Topic',
    'Subtopic',
    'Question',
    'Question Hindi',
    'Option A',
    'Option B',
    'Option C',
    'Option D',
    'Correct Answer',
    'Explanation',
    'Shortcut Trick',
    'Difficulty',
    'Hint',
    'Time Limit',
    'Exam Category',
    'Language',
  ];

  static Future<File> saveTemplateXlsx() async {
    final rows = <List<String>>[
      headers,
      [
        'imp_ana_01',
        'Analogy',
        'Word Relation',
        'Book : Author :: Painting : ?',
        'पुस्तक : लेखक :: चित्र : ?',
        'Painter',
        'Frame',
        'Canvas',
        'Museum',
        'A',
        'A book is created by an Author; similarly a painting is created by a Painter.',
        'Match Creator -> Creation relationship.',
        'Easy',
        'Who creates the painting?',
        '45',
        'SSC',
        'bilingual',
      ],
      [
        'imp_syl_01',
        'Syllogism',
        'All + Some',
        'Statements: 1. All Stars are Moons. 2. Some Moons are Suns. Conclusions: I. Some Stars are Suns. II. Some Moons are Stars.',
        'कथन: 1. सभी तारे चंद्रमा हैं। 2. कुछ चंद्रमा सूर्य हैं। निष्कर्ष: I. कुछ तारे सूर्य हैं। II. कुछ चंद्रमा तारे हैं।',
        'Only I follows',
        'Only II follows',
        'Both follow',
        'Neither follows',
        'B',
        'All Stars are Moons implies Some Moons are Stars (II). No definite link between Stars and Suns.',
        'All A are B always implies Some B are A.',
        'Medium',
        'Check conversion of All Stars are Moons.',
        '60',
        'Banking',
        'bilingual',
      ],
    ];

    final bytes = _buildMinimalXlsx('ReasoningQuestions', rows);
    final dir = await getApplicationDocumentsDirectory();
    final outFile = File(p.join(dir.path, 'Reasoning_Master_Template.xlsx'));
    await outFile.writeAsBytes(bytes, flush: true);
    return outFile;
  }

  static Future<File> saveTemplateCsv() async {
    final lines = [
      headers.map(_csvEscape).join(','),
      [
        'imp_ns_01',
        'Number Series',
        'Square + 1',
        'Find missing number: 2, 5, 10, 17, 26, ?',
        'लुप्त संख्या ज्ञात करें: 2, 5, 10, 17, 26, ?',
        '35',
        '37',
        '39',
        '41',
        'B',
        'Pattern is n² + 1: 1²+1=2, 2²+1=5 ... 6²+1=37.',
        'Check n² + 1 near each term.',
        'Easy',
        '6 squared plus 1.',
        '45',
        'Railway',
        'bilingual',
      ].map(_csvEscape).join(','),
    ];
    final dir = await getApplicationDocumentsDirectory();
    final outFile = File(p.join(dir.path, 'Reasoning_Master_Template.csv'));
    await outFile.writeAsString(lines.join('\n'), flush: true);
    return outFile;
  }

  static ExcelImportParseResult parseBytes(Uint8List bytes, String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.csv') || lower.endsWith('.tsv')) {
      final text = utf8.decode(bytes, allowMalformed: true);
      final rows = _parseCsv(text, delimiter: lower.endsWith('.tsv') ? '\t' : ',');
      return _rowsToQuestions(rows);
    }
    final rows = _parseXlsxRows(bytes);
    return _rowsToQuestions(rows);
  }

  static ExcelImportParseResult _rowsToQuestions(List<List<String>> rows) {
    if (rows.isEmpty) {
      return const ExcelImportParseResult(
        questions: [],
        warnings: ['No rows found in file.'],
        totalRowsRead: 0,
      );
    }

    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    int col(List<String> names) {
      for (int i = 0; i < header.length; i++) {
        for (final n in names) {
          if (header[i] == n || header[i].contains(n)) return i;
        }
      }
      return -1;
    }

    final idCol = col(['question id', 'qid', 'id']);
    final topicCol = col(['topic', 'category']);
    final subCol = col(['subtopic', 'sub topic', 'sub_topic']);
    final qCol = col(['question']);
    final qHiCol = col(['question hindi', 'question_hi', 'hindi question']);
    final aCol = col(['option a', 'opt a', 'option_a']);
    final bCol = col(['option b', 'opt b', 'option_b']);
    final cCol = col(['option c', 'opt c', 'option_c']);
    final dCol = col(['option d', 'opt d', 'option_d']);
    final ansCol = col(['correct answer', 'correct', 'answer', 'ans']);
    final expCol = col(['explanation', 'solution']);
    final trickCol = col(['shortcut trick', 'trick', 'shortcut']);
    final diffCol = col(['difficulty', 'level']);
    final hintCol = col(['hint']);
    final timeCol = col(['time limit', 'time']);
    final examCol = col(['exam category', 'exam']);
    final langCol = col(['language', 'lang']);

    final questions = <ReasoningQuestion>[];
    final warnings = <String>[];

    String cell(List<String> row, int idx) =>
        (idx >= 0 && idx < row.length) ? row[idx].trim() : '';

    for (int r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.every((e) => e.trim().isEmpty)) continue;

      final qText = cell(row, qCol);
      final oA = cell(row, aCol);
      final oB = cell(row, bCol);
      if (qText.isEmpty || oA.isEmpty || oB.isEmpty) {
        warnings.add('Row ${r + 1}: Missing question or options A/B.');
        continue;
      }

      final rawTopic = cell(row, topicCol);
      final matchedTopic = ReasoningTopicsCatalog.findByNameOrId(rawTopic);
      final topicId = matchedTopic?.id ?? 'analogy';
      if (matchedTopic == null && rawTopic.isNotEmpty) {
        warnings.add('Row ${r + 1}: Topic "$rawTopic" mapped to Analogy.');
      }

      final oC = cell(row, cCol).isNotEmpty ? cell(row, cCol) : 'None of these';
      final oD = cell(row, dCol).isNotEmpty ? cell(row, dCol) : 'All of these';
      final opts = [oA, oB, oC, oD];

      final rawAns = cell(row, ansCol);
      final correctIdx = _resolveAnswerIndex(rawAns, opts);
      final rawId = cell(row, idCol);
      final qId = rawId.isNotEmpty
          ? rawId
          : 'imp_${topicId}_${DateTime.now().millisecondsSinceEpoch}_$r';

      final timeParsed = int.tryParse(cell(row, timeCol)) ?? 45;

      questions.add(
        ReasoningQuestion(
          id: qId,
          topicId: topicId,
          subtopic: cell(row, subCol).isNotEmpty ? cell(row, subCol) : 'Imported',
          question: qText,
          questionHi: cell(row, qHiCol),
          options: opts,
          optionsHi: opts,
          correctIndex: correctIdx,
          explanation: cell(row, expCol).isNotEmpty
              ? cell(row, expCol)
              : 'Correct answer is ${opts[correctIdx]}.',
          shortcutTrick: cell(row, trickCol),
          difficulty: DifficultyLevelExt.fromString(cell(row, diffCol)),
          hint: cell(row, hintCol),
          timeLimitSeconds: timeParsed.clamp(15, 300),
          examCategory: cell(row, examCol).isNotEmpty ? cell(row, examCol) : 'SSC',
          language: cell(row, langCol).isNotEmpty ? cell(row, langCol) : 'bilingual',
          isImported: true,
        ),
      );
    }

    return ExcelImportParseResult(
      questions: questions,
      warnings: warnings,
      totalRowsRead: rows.length - 1,
    );
  }

  static int _resolveAnswerIndex(String raw, List<String> opts) {
    final a = raw.trim().toLowerCase();
    if (a == 'a' || a == '1' || a == 'option a') return 0;
    if (a == 'b' || a == '2' || a == 'option b') return 1;
    if (a == 'c' || a == '3' || a == 'option c') return 2;
    if (a == 'd' || a == '4' || a == 'option d') return 3;
    for (int i = 0; i < opts.length; i++) {
      if (opts[i].trim().toLowerCase() == a) return i;
    }
    return 0;
  }

  static String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static List<List<String>> _parseCsv(String input, {String delimiter = ','}) {
    final rows = <List<String>>[];
    final currentRow = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            buf.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          buf.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == delimiter) {
          currentRow.add(buf.toString());
          buf.clear();
        } else if (ch == '\r') {
          continue;
        } else if (ch == '\n') {
          currentRow.add(buf.toString());
          rows.add(List<String>.from(currentRow));
          currentRow.clear();
          buf.clear();
        } else {
          buf.write(ch);
        }
      }
    }
    if (buf.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(buf.toString());
      rows.add(currentRow);
    }
    return rows;
  }

  // ================= MINIMAL PURE-DART XLSX ZIP/XML READER & WRITER =================

  static List<List<String>> _parseXlsxRows(Uint8List bytes) {
    final entries = _unzipEntries(bytes);
    if (entries.isEmpty) return [];

    final sharedStrings = <String>[];
    final ssBytes = entries['xl/sharedStrings.xml'];
    if (ssBytes != null) {
      final ssXml = utf8.decode(ssBytes, allowMalformed: true);
      final siRegex = RegExp(r'<si\b[^>]*>(.*?)</si>', dotAll: true);
      final tRegex = RegExp(r'<t\b[^>]*>(.*?)</t>', dotAll: true);
      for (final si in siRegex.allMatches(ssXml)) {
        final inner = si.group(1) ?? '';
        final buf = StringBuffer();
        for (final t in tRegex.allMatches(inner)) {
          buf.write(_xmlUnescape(t.group(1) ?? ''));
        }
        sharedStrings.add(buf.toString());
      }
    }

    String? sheetKey;
    for (final k in entries.keys) {
      if (k.startsWith('xl/worksheets/sheet') && k.endsWith('.xml')) {
        sheetKey = k;
        break;
      }
    }
    if (sheetKey == null) return [];

    final sheetXml = utf8.decode(entries[sheetKey]!, allowMalformed: true);
    final rows = <List<String>>[];
    final rowRegex = RegExp(r'<row\b[^>]*>(.*?)</row>', dotAll: true);
    final cellRegex = RegExp(r'<c\b([^>]*)>(.*?)</c>', dotAll: true);
    final refRegex = RegExp(r'r="([A-Z]+)\d+"');
    final typeRegex = RegExp(r't="([^"]+)"');
    final valRegex = RegExp(r'<v[^>]*>(.*?)</v>', dotAll: true);
    final inlineRegex = RegExp(r'<t[^>]*>(.*?)</t>', dotAll: true);

    for (final rMatch in rowRegex.allMatches(sheetXml)) {
      final rBody = rMatch.group(1) ?? '';
      final cells = <int, String>{};
      int maxCol = -1;

      for (final cMatch in cellRegex.allMatches(rBody)) {
        final attrs = cMatch.group(1) ?? '';
        final body = cMatch.group(2) ?? '';
        final refMatch = refRegex.firstMatch(attrs);
        final colIdx = refMatch != null ? _colLettersToIndex(refMatch.group(1)!) : (maxCol + 1);
        if (colIdx > maxCol) maxCol = colIdx;

        final cType = typeRegex.firstMatch(attrs)?.group(1) ?? '';
        String value = '';
        if (cType == 'inlineStr') {
          value = _xmlUnescape(inlineRegex.firstMatch(body)?.group(1) ?? '');
        } else {
          final vRaw = valRegex.firstMatch(body)?.group(1) ?? '';
          if (cType == 's') {
            final idx = int.tryParse(vRaw) ?? -1;
            value = (idx >= 0 && idx < sharedStrings.length) ? sharedStrings[idx] : '';
          } else {
            value = _xmlUnescape(vRaw);
          }
        }
        cells[colIdx] = value;
      }

      if (maxCol >= 0) {
        rows.add(List.generate(maxCol + 1, (i) => cells[i] ?? ''));
      }
    }
    return rows;
  }

  static int _colLettersToIndex(String letters) {
    int col = 0;
    for (int i = 0; i < letters.length; i++) {
      col = col * 26 + (letters.codeUnitAt(i) - 64);
    }
    return col - 1;
  }

  static String _indexToColLetters(int index) {
    int n = index + 1;
    final buf = StringBuffer();
    while (n > 0) {
      final rem = (n - 1) % 26;
      buf.writeCharCode(65 + rem);
      n = (n - 1) ~/ 26;
    }
    return buf.toString().split('').reversed.join();
  }

  static Map<String, Uint8List> _unzipEntries(Uint8List bytes) {
    final result = <String, Uint8List>{};
    int offset = 0;
    while (offset + 30 <= bytes.length) {
      final sig = _readUint32(bytes, offset);
      if (sig != 0x04034B50) break;
      final flags = _readUint16(bytes, offset + 6);
      final method = _readUint16(bytes, offset + 8);
      int compSize = _readUint32(bytes, offset + 18);
      final nameLen = _readUint16(bytes, offset + 26);
      final extraLen = _readUint16(bytes, offset + 28);
      final nameStart = offset + 30;
      if (nameStart + nameLen + extraLen > bytes.length) break;
      final name = utf8.decode(bytes.sublist(nameStart, nameStart + nameLen), allowMalformed: true);
      final dataStart = nameStart + nameLen + extraLen;

      if ((flags & 0x08) != 0 && compSize == 0) {
        // Scan for next local file header or central directory signature
        int scan = dataStart;
        while (scan + 4 <= bytes.length) {
          final s = _readUint32(bytes, scan);
          if (s == 0x08074B50 && scan + 16 <= bytes.length) {
            compSize = scan - dataStart;
            break;
          }
          if (s == 0x04034B50 || s == 0x02014B50) {
            compSize = scan - dataStart;
            break;
          }
          scan++;
        }
      }
      if (dataStart + compSize > bytes.length) break;
      final rawData = bytes.sublist(dataStart, dataStart + compSize);
      if (method == 0) {
        result[name] = rawData;
      } else if (method == 8) {
        try {
          result[name] = Uint8List.fromList(ZLibCodec(raw: true).decode(rawData));
        } catch (_) {}
      }
      offset = dataStart + compSize;
      if ((flags & 0x08) != 0 && offset + 16 <= bytes.length && _readUint32(bytes, offset) == 0x08074B50) {
        offset += 16;
      }
    }
    return result;
  }

  static Uint8List _buildMinimalXlsx(String sheetName, List<List<String>> rows) {
    final sheetRowsXml = StringBuffer();
    for (int r = 0; r < rows.length; r++) {
      sheetRowsXml.write('<row r="${r + 1}">');
      for (int c = 0; c < rows[r].length; c++) {
        final ref = '${_indexToColLetters(c)}${r + 1}';
        final text = _xmlEscape(rows[r][c]);
        sheetRowsXml.write('<c r="$ref" t="inlineStr"><is><t>$text</t></is></c>');
      }
      sheetRowsXml.write('</row>');
    }

    final files = <String, List<int>>{
      '[Content_Types].xml': utf8.encode(
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        '</Types>',
      ),
      '_rels/.rels': utf8.encode(
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
      ),
      'xl/workbook.xml': utf8.encode(
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets><sheet name="${_xmlEscape(sheetName)}" sheetId="1" r:id="rId1"/></sheets>'
        '</workbook>',
      ),
      'xl/_rels/workbook.xml.rels': utf8.encode(
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
        '</Relationships>',
      ),
      'xl/worksheets/sheet1.xml': utf8.encode(
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<sheetData>$sheetRowsXml</sheetData>'
        '</worksheet>',
      ),
    };

    return _buildZip(files);
  }

  static Uint8List _buildZip(Map<String, List<int>> files) {
    final out = BytesBuilder();
    final centralDir = BytesBuilder();
    int entryCount = 0;

    files.forEach((name, data) {
      final nameBytes = utf8.encode(name);
      final crc = _crc32(data);
      final localOffset = out.length;

      out.add(_u32(0x04034B50));
      out.add(_u16(20));
      out.add(_u16(0));
      out.add(_u16(0)); // stored
      out.add(_u16(0));
      out.add(_u16(0));
      out.add(_u32(crc));
      out.add(_u32(data.length));
      out.add(_u32(data.length));
      out.add(_u16(nameBytes.length));
      out.add(_u16(0));
      out.add(nameBytes);
      out.add(data);

      centralDir.add(_u32(0x02014B50));
      centralDir.add(_u16(20));
      centralDir.add(_u16(20));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u32(crc));
      centralDir.add(_u32(data.length));
      centralDir.add(_u32(data.length));
      centralDir.add(_u16(nameBytes.length));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u16(0));
      centralDir.add(_u32(0));
      centralDir.add(_u32(localOffset));
      centralDir.add(nameBytes);
      entryCount++;
    });

    final cdOffset = out.length;
    final cdBytes = centralDir.toBytes();
    out.add(cdBytes);

    out.add(_u32(0x06054B50));
    out.add(_u16(0));
    out.add(_u16(0));
    out.add(_u16(entryCount));
    out.add(_u16(entryCount));
    out.add(_u32(cdBytes.length));
    out.add(_u32(cdOffset));
    out.add(_u16(0));

    return out.toBytes();
  }

  static int _readUint16(Uint8List b, int o) => b[o] | (b[o + 1] << 8);
  static int _readUint32(Uint8List b, int o) =>
      b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);
  static List<int> _u16(int v) => [v & 0xFF, (v >> 8) & 0xFF];
  static List<int> _u32(int v) =>
      [v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF];

  static int _crc32(List<int> data) {
    int crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc ^= byte;
      for (int i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : (crc >> 1);
      }
    }
    return (~crc) & 0xFFFFFFFF;
  }

  static String _xmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _xmlUnescape(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}
