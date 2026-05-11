import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/theme/theme.dart';
import '../application/csv_exporter_provider.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  String? _result;
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: const Text('Export CSV')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Semua transaksi diekspor ke file CSV (UTF-8). Buka pakai '
                'Excel / Google Sheets / Numbers untuk analisis lanjutan.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: tokens.spacing.lg),
              FilledButton.icon(
                onPressed: _isBusy ? null : _exportToAppFolder,
                icon: const Icon(Icons.save_alt_outlined),
                label: Text(_isBusy ? 'Mengekspor…' : 'Simpan ke folder app'),
              ),
              SizedBox(height: tokens.spacing.sm),
              OutlinedButton.icon(
                onPressed: _isBusy ? null : _copyToClipboard,
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Salin ke clipboard'),
              ),
              if (_result != null) ...[
                SizedBox(height: tokens.spacing.lg),
                Text(_result!, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportToAppFolder() async {
    setState(() => _isBusy = true);
    try {
      final csv = await ref.read(csvExporterProvider).exportAll();
      final dir = await getApplicationDocumentsDirectory();
      final ts = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      final file = File(p.join(dir.path, 'vinely-export-$ts.csv'));
      await file.writeAsString(csv);
      setState(() => _result = 'Disimpan di: ${file.path}');
    } catch (e) {
      setState(() => _result = 'Gagal export: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _copyToClipboard() async {
    setState(() => _isBusy = true);
    try {
      final csv = await ref.read(csvExporterProvider).exportAll();
      await Clipboard.setData(ClipboardData(text: csv));
      setState(() => _result = 'CSV (${csv.length} chars) tersalin ke clipboard.');
    } catch (e) {
      setState(() => _result = 'Gagal salin: $e');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
