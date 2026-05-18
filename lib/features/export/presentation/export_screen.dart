import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/repository_providers.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/theme/typography.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  DateTime _start = DateTime.now().subtract(const Duration(days: 7));
  DateTime _end = DateTime.now();
  ScanType? _scanType;
  String? _workField;
  bool _loading = false;

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _export() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(exportRepositoryProvider);
      final file = await repo.exportCsv(
        start: _start,
        end: _end,
        scanType: _scanType,
        workField: _workField,
      );
      await repo.shareCsv(file);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV exported and ready to share')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Export Attendance'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Export Settings', style: AppTypography.titleLarge(context)),
                const SizedBox(height: 20),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: Text('${_start.year}-${_start.month}-${_start.day}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(isStart: true),
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: Text('${_end.year}-${_end.month}-${_end.day}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(isStart: false),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ScanType?>(
                  value: _scanType,
                  decoration: const InputDecoration(labelText: 'Scan Type'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All')),
                    DropdownMenuItem(value: ScanType.nfc, child: Text('NFC')),
                    DropdownMenuItem(value: ScanType.qr, child: Text('QR')),
                  ],
                  onChanged: (v) => setState(() => _scanType = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Work Field (optional)',
                  ),
                  onChanged: (v) => _workField = v.isEmpty ? null : v,
                ),
                const SizedBox(height: 24),
                GradientGlassButton(
                  label: 'Export & Share CSV',
                  icon: Icons.share,
                  loading: _loading,
                  onPressed: _export,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
