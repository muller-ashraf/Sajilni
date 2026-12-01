part of 'reports_cubit.dart';

@immutable
class StudentHistoryEntry {
  final DateTime date;
  final bool? isPresent;
  final bool? isHomeworkDone;

  const StudentHistoryEntry({
    required this.date,
    this.isPresent,
    this.isHomeworkDone,
  });
}

@immutable
class StudentReportSummary {
  final StudentModel student;
  final String groupName;
  final int presentCount;
  final int attendanceTotal;
  final int homeworkDoneCount;
  final int homeworkTotal;
  final List<StudentHistoryEntry> history;

  const StudentReportSummary({
    required this.student,
    required this.groupName,
    required this.presentCount,
    required this.attendanceTotal,
    required this.homeworkDoneCount,
    required this.homeworkTotal,
    required this.history,
  });

  double get attendanceRate =>
      attendanceTotal == 0 ? 0.0 : presentCount / attendanceTotal;

  double get homeworkRate =>
      homeworkTotal == 0 ? 0.0 : homeworkDoneCount / homeworkTotal;

  int get attendancePercent => (attendanceRate * 100).round();

  int get homeworkPercent => (homeworkRate * 100).round();

  bool get isGoodStanding =>
      attendanceTotal == 0 || attendanceRate >= 0.75;
}

@immutable
sealed class ReportsState {}

final class ReportsInitial extends ReportsState {}

final class ReportsLoading extends ReportsState {}

final class ReportsLoaded extends ReportsState {
  final List<GroupModel> groups;
  final List<StudentReportSummary> allReports;
  final int? selectedGroupId;
  final String searchQuery;

  ReportsLoaded({
    required this.groups,
    required this.allReports,
    this.selectedGroupId,
    this.searchQuery = '',
  });

  List<StudentReportSummary> get filteredReports {
    final query = searchQuery.trim().toLowerCase();
    return allReports.where((report) {
      final matchesGroup = selectedGroupId == null ||
          report.student.groupId == selectedGroupId;
      final matchesSearch = query.isEmpty ||
          report.student.name.toLowerCase().contains(query);
      return matchesGroup && matchesSearch;
    }).toList();
  }

  GroupModel? get selectedGroup {
    if (selectedGroupId == null) return null;
    for (final g in groups) {
      if (g.id == selectedGroupId) return g;
    }
    return null;
  }

  int get averageAttendancePercent {
    final reports = filteredReports;
    var totalPresent = 0;
    var totalRecords = 0;
    for (final r in reports) {
      totalPresent += r.presentCount;
      totalRecords += r.attendanceTotal;
    }
    if (totalRecords == 0) return 0;
    return ((totalPresent / totalRecords) * 100).round();
  }

  int get averageHomeworkPercent {
    final reports = filteredReports;
    var totalDone = 0;
    var totalRecords = 0;
    for (final r in reports) {
      totalDone += r.homeworkDoneCount;
      totalRecords += r.homeworkTotal;
    }
    if (totalRecords == 0) return 0;
    return ((totalDone / totalRecords) * 100).round();
  }

  ReportsLoaded copyWith({
    int? selectedGroupId,
    bool clearSelectedGroup = false,
    String? searchQuery,
  }) {
    return ReportsLoaded(
      groups: groups,
      allReports: allReports,
      selectedGroupId:
          clearSelectedGroup ? null : (selectedGroupId ?? this.selectedGroupId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final class ReportsError extends ReportsState {
  final String message;

  ReportsError(this.message);
}
