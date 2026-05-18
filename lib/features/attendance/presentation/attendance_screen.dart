import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/core/utils/date_utils.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/attendance_provider.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/loading_skeleton.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceStreamProvider);
    final scanFilter = ref.watch(attendanceScanTypeFilterProvider);

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Attendance Records'),
        ),
        body: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: scanFilter == null,
                    onSelected: (_) =>
                        ref.read(attendanceScanTypeFilterProvider.notifier).state = null,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('NFC'),
                    selected: scanFilter == ScanType.nfc,
                    onSelected: (_) => ref
                        .read(attendanceScanTypeFilterProvider.notifier)
                        .state = ScanType.nfc,
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('QR'),
                    selected: scanFilter == ScanType.qr,
                    onSelected: (_) => ref
                        .read(attendanceScanTypeFilterProvider.notifier)
                        .state = ScanType.qr,
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('Today'),
                    onPressed: () {
                      ref.read(attendanceDateFilterProvider.notifier).state =
                          AppDateUtils.formatDate(DateTime.now());
                    },
                  ),
                  ActionChip(
                    label: const Text('Clear'),
                    onPressed: () {
                      ref.read(attendanceDateFilterProvider.notifier).state = null;
                      ref.read(attendanceSearchProvider.notifier).state = '';
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) =>
                    ref.read(attendanceSearchProvider.notifier).state = v,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Search by name...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: attendanceAsync.when(
                data: (records) {
                  if (records.isEmpty) {
                    return const EmptyState(message: 'No attendance records');
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(attendanceStreamProvider);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: records.length,
                      itemBuilder: (context, i) {
                        final r = records[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            animated: false,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: r.scanType == ScanType.nfc
                                        ? AppColors.accentGreen.withValues(alpha: 0.2)
                                        : AppColors.cyan.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    r.scanType == ScanType.nfc
                                        ? Icons.nfc
                                        : Icons.qr_code,
                                    color: r.scanType == ScanType.nfc
                                        ? AppColors.accentGreen
                                        : AppColors.cyan,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.userName,
                                        style: AppTypography.titleLarge(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        r.workField,
                                        style: AppTypography.bodyMedium(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        AppDateUtils.formatDisplay(r.timestamp),
                                        style: AppTypography.label(context),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: LoadingSkeleton(),
                ),
                error: (e, _) => EmptyState(message: '$e'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
