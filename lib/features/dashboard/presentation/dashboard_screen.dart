import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p021/providers/attendance_provider.dart';
import 'package:p021/providers/session_provider.dart';
import 'package:p021/providers/users_provider.dart';
import 'package:p021/routes/app_routes.dart';
import 'package:p021/shared/backgrounds/eco_background.dart';
import 'package:p021/shared/widgets/glass_card.dart';
import 'package:p021/shared/widgets/loading_skeleton.dart';
import 'package:p021/shared/widgets/section_header.dart';
import 'package:p021/theme/colors.dart';
import 'package:p021/theme/typography.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userCount = ref.watch(userCountProvider);
    final todayCount = ref.watch(todayAttendanceCountProvider);
    final chartData = ref.watch(weeklyAttendanceChartProvider);
    final sessions = ref.watch(allSessionsProvider);

    return EcoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text('Analytics Dashboard'),
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(userCountProvider);
            ref.invalidate(weeklyAttendanceChartProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total Users',
                      value: userCount.when(
                        data: (c) => '$c',
                        loading: () => '...',
                        error: (_, __) => '—',
                      ),
                      icon: Icons.people,
                      color: AppColors.sageLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Today',
                      value: todayCount.when(
                        data: (c) => '$c',
                        loading: () => '...',
                        error: (_, __) => '—',
                      ),
                      icon: Icons.check_circle_outline,
                      color: AppColors.sage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              sessions.when(
                data: (list) {
                  final active = list.where((s) => s.active).length;
                  return _StatCard(
                    title: 'Active Sessions',
                    value: '$active',
                    icon: Icons.event_available,
                    color: AppColors.sageDark,
                  );
                },
                loading: () => const LoadingSkeleton(count: 1),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: '7-day attendance',
                subtitle: 'Daily check-ins for the past week',
              ),
              GlassCard(
                animated: false,
                child: SizedBox(
                  height: 200,
                  child: chartData.when(
                    data: (data) => _AttendanceChart(data: data),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const EmptyState(message: 'Chart unavailable'),
                  ),
                ),
              ),
              const SectionHeader(title: 'Shortcuts'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _QuickLink(
                    label: 'Users',
                    icon: Icons.people_outline,
                    onTap: () => context.push(AppRoutes.users),
                  ),
                  _QuickLink(
                    label: 'Attendance',
                    icon: Icons.history,
                    onTap: () => context.push(AppRoutes.attendance),
                  ),
                  _QuickLink(
                    label: 'Export CSV',
                    icon: Icons.download,
                    onTap: () => context.push(AppRoutes.export),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      glow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.displayLarge(context).copyWith(fontSize: 28),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: AppTypography.label(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.05, end: 0);
  }
}

class _AttendanceChart extends StatelessWidget {
  const _AttendanceChart({required this.data});
  final Map<String, int> data;

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    if (entries.isEmpty) {
      return const EmptyState(message: 'No attendance data yet');
    }

    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble() + 2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.glassBorder,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= entries.length) return const SizedBox();
                final date = DateTime.tryParse(entries[i].key);
                final label = date != null
                    ? DateFormat('E').format(date)
                    : entries[i].key.substring(5);
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(entries.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: entries[i].value.toDouble(),
                gradient: const LinearGradient(
                  colors: [AppColors.sageDark, AppColors.sage, AppColors.sageLight],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                width: 16,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.sage, size: 20),
          const SizedBox(width: 8),
          Text(label, style: AppTypography.bodyLarge(context)),
        ],
      ),
    );
  }
}
