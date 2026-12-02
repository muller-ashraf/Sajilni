part of 'reports_cubit.dart';

@immutable
sealed class ReportsState {}

final class ReportsInitial extends ReportsState {}

final class ReportsLoading extends ReportsState {}

final class ReportsLoaded extends ReportsState {
  final List<Group> groups;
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

  Group? get selectedGroup {
    if (selectedGroupId == null) return null;
    for (final g in groups) {
      if (g.id == selectedGroupId) return g;
    }
    return null;
  }

  /// Builds class sections for all currently selected groups, including every
  /// student in each selected class regardless of search text.
  List<ClassReportSection> get selectedClassSections {
    final targetGroups =
        selectedGroup != null ? [selectedGroup!] : groups;
    return targetGroups
        .map(
          (group) => ClassReportSection(
            group: group,
            students: allReports
                .where((r) => r.student.groupId == group.id)
                .toList(),
          ),
        )
        .toList();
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
