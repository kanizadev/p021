import 'dart:io';

import 'package:csv/csv.dart';
import 'package:p021/core/utils/date_utils.dart';
import 'package:p021/models/attendance_model.dart';
import 'package:p021/models/scan_type.dart';
import 'package:p021/repositories/attendance_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportRepository {
  ExportRepository({AttendanceRepository? attendanceRepository})
      : _attendanceRepository =
            attendanceRepository ?? AttendanceRepository();

  final AttendanceRepository _attendanceRepository;

  Future<File> exportCsv({
    required DateTime start,
    required DateTime end,
    ScanType? scanType,
    String? workField,
  }) async {
    final records = await _attendanceRepository.fetchForExport(
      start: start,
      end: end,
      scanType: scanType,
      workField: workField,
    );

    final rows = <List<String>>[
      [
        'Name',
        'Position Name',
        'Department',
        'Work Field',
        'Scan Type',
        'Date',
        'Time',
      ],
      ...records.map(_rowFromAttendance),
    ];

    final csv = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final fileName =
        'attendance_${AppDateUtils.formatDate(start)}_${AppDateUtils.formatDate(end)}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csv);
    return file;
  }

  List<String> _rowFromAttendance(AttendanceModel a) => [
        a.userName,
        a.positionName ?? '',
        a.department ?? '',
        a.workField,
        a.scanType.value.toUpperCase(),
        a.date,
        AppDateUtils.formatTime(a.timestamp),
      ];

  Future<void> shareCsv(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: 'Attendance Export');
  }
}
