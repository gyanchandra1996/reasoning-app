import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_services/master_excel_service.dart';
import '../reasoning_widgets/arena_theme.dart';

class ExcelImportSheet extends StatefulWidget {
  const ExcelImportSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ExcelImportSheet(),
    );
  }

  @override
  State<ExcelImportSheet> createState() => _ExcelImportSheetState();
}

class _ExcelImportSheetState extends State<ExcelImportSheet> {
  static const MethodChannel _shareChannel = MethodChannel('com.reasoning.arena/share');
  bool _busy = false;
  String? _statusMsg;
  String? _fileName;
  ExcelImportParseResult? _parsed;

  Future<void> _exportTemplate({required bool xlsx}) async {
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    try {
      final file = xlsx
          ? await MasterExcelService.saveTemplateXlsx()
          : await MasterExcelService.saveTemplateCsv();
      setState(() {
        _busy = false;
        _statusMsg = 'Template saved to:\n${file.path}';
      });
      try {
        await _shareChannel.invokeMethod('shareFile', {
          'path': file.path,
          'title': xlsx ? 'Reasoning_Master_Template.xlsx' : 'Reasoning_Master_Template.csv',
        });
      } catch (_) {}
    } catch (e) {
      setState(() {
        _busy = false;
        _statusMsg = 'Failed to create template: $e';
      });
    }
  }

  Future<void> _pickAndParseFile() async {
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'csv', 'tsv'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final picked = res.files.single;
      final bytes = picked.bytes ?? await File(picked.path!).readAsBytes();
      final parsed = MasterExcelService.parseBytes(bytes, picked.name);
      setState(() {
        _busy = false;
        _fileName = picked.name;
        _parsed = parsed;
        _statusMsg = 'Parsed ${parsed.questions.length} valid questions from ${picked.name}.';
      });
    } catch (e) {
      setState(() {
        _busy = false;
        _statusMsg = 'Could not parse file: $e';
      });
    }
  }

  Future<void> _commitImport() async {
    if (_parsed == null || _parsed!.questions.isEmpty) return;
    setState(() => _busy = true);
    final inserted = await context
        .read<ReasoningProvider>()
        .importExcelQuestions(_parsed!.questions);
    setState(() {
      _busy = false;
      _statusMsg = 'Imported $inserted new questions! Duplicate entries were automatically skipped.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.table_view_rounded, color: ArenaTheme.accentTeal),
                SizedBox(width: 8),
                Text(
                  'Master Excel Question Importer',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Import bilingual questions (.xlsx or .csv) topic-wise. Questions automatically route to their matching Reasoning Topic & Game without modifying code.',
              style: TextStyle(fontSize: 12.5, color: ArenaTheme.textMuted),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _exportTemplate(xlsx: true),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('Excel Template'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _exportTemplate(xlsx: false),
                    icon: const Icon(Icons.description_outlined, size: 17),
                    label: const Text('CSV Template'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _pickAndParseFile,
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(_fileName == null ? 'Select .xlsx / .csv File' : 'Picked: $_fileName'),
              ),
            ),
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_statusMsg != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF99F6E4)),
                ),
                child: Text(
                  _statusMsg!,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            if (_parsed != null && _parsed!.questions.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: ArenaTheme.success),
                  onPressed: _busy ? null : _commitImport,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: Text('Import ${_parsed!.questions.length} Questions Now'),
                ),
              ),
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
