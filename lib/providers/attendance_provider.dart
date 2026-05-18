import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p021/models/attendance_model.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/providers/repository_providers.dart';

final attendanceDateFilterProvider = StateProvider<String?>((ref) => null);
final attendanceScanTypeFilterProvider = StateProvider<ScanType?>((ref) => null);
final attendanceWorkFieldFilterProvider = StateProvider<String?>((ref) => null);
final attendanceSearchProvider = StateProvider<String>((ref) => '');

final attendanceStreamProvider = StreamProvider<List<AttendanceModel>>((ref) {
  return ref.watch(attendanceRepositoryProvider).watchAttendance(
        date: ref.watch(attendanceDateFilterProvider),
        scanType: ref.watch(attendanceScanTypeFilterProvider),
        workField: ref.watch(attendanceWorkFieldFilterProvider),
        searchQuery: ref.watch(attendanceSearchProvider),
      );
});

final todayAttendanceCountProvider = StreamProvider<int>((ref) {
  return ref.watch(attendanceRepositoryProvider).watchTodayCount();
});

final weeklyAttendanceChartProvider =
    FutureProvider<Map<String, int>>((ref) async {
  return ref.watch(attendanceRepositoryProvider).getLast7DaysCounts();
});
