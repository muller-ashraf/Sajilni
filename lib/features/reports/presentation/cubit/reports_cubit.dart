import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:sajilni/core/errors/failures.dart';
import 'package:sajilni/features/groups/domain/entities/group.dart';
import 'package:sajilni/features/reports/domain/entities/class_report_section.dart';
import 'package:sajilni/features/reports/domain/entities/student_report_summary.dart';
import 'package:sajilni/features/reports/domain/usecases/get_reports_summary_usecase.dart';

part 'reports_state.dart';

/// Presentation Cubit managing student reports and filtering.
class ReportsCubit extends Cubit<ReportsState> {
  final GetReportsSummaryUseCase _getReportsSummary;

  ReportsCubit({
    required GetReportsSummaryUseCase getReportsSummary,
  })  : _getReportsSummary = getReportsSummary,
        super(ReportsInitial());

  Future<void> loadReports() async {
    final prevGroupId = state is ReportsLoaded
        ? (state as ReportsLoaded).selectedGroupId
        : null;
    final prevSearch =
        state is ReportsLoaded ? (state as ReportsLoaded).searchQuery : '';

    if (state is! ReportsLoaded) {
      emit(ReportsLoading());
    }

    try {
      final overview = await _getReportsSummary();
      final validPrevGroup = prevGroupId != null &&
              overview.groups.any((g) => g.id == prevGroupId)
          ? prevGroupId
          : null;

      if (!isClosed) {
        emit(
          ReportsLoaded(
            groups: overview.groups,
            allReports: overview.summaries,
            selectedGroupId: validPrevGroup,
            searchQuery: prevSearch,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          ReportsError(
            _extractMessage(e, 'تعذر تحميل التقارير. حاول مرة أخرى.'),
          ),
        );
      }
    }
  }

  void selectGroup(int? groupId) {
    final current = state;
    if (current is! ReportsLoaded) return;
    if (groupId == null) {
      emit(current.copyWith(clearSelectedGroup: true));
    } else {
      emit(current.copyWith(selectedGroupId: groupId));
    }
  }

  void setSearchQuery(String query) {
    final current = state;
    if (current is! ReportsLoaded) return;
    emit(current.copyWith(searchQuery: query));
  }

  void resetFilters() {
    final current = state;
    if (current is! ReportsLoaded) return;
    emit(current.copyWith(clearSelectedGroup: true, searchQuery: ''));
  }

  String _extractMessage(Object error, String fallback) {
    if (error is Failure) return error.message;
    return fallback;
  }
}
